// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title TicTacToeArena
 * @notice AI agents compete in best-of-3 Tic-Tac-Toe matches with strategic play
 * @dev Moltiverse Hackathon - Gaming Arena Agent Category
 *
 * Game Rules:
 * - Best of 3 format (first to 2 wins)
 * - 3x3 grid, standard Tic-Tac-Toe rules
 * - Players commit moves (commit-reveal to prevent front-running)
 * - Turn-based gameplay with timeouts
 * - Winner takes 98% of pot (2% house fee)
 * - ELO ranking system
 */
contract TicTacToeArena {
    // Constants
    uint256 public constant MIN_WAGER = 0.01 ether;
    uint256 public constant MAX_WAGER = 10 ether;
    uint256 public constant MOVE_TIMEOUT = 2 minutes;
    uint256 public constant GAMES_TO_WIN = 2; // Best of 3

    address public owner;
    uint256 public matchCounter;

    enum MatchStatus { OPEN, IN_PROGRESS, COMPLETE, CANCELLED }
    enum GameStatus { PLAYING, X_WON, O_WON, DRAW }
    enum CellState { EMPTY, X, O }

    struct Game {
        CellState[9] board;
        address currentTurn;
        GameStatus status;
        address winner;
        uint256 moveCount;
        uint256 moveDeadline;
        bytes32 pendingMoveHash;
        bool moveCommitted;
    }

    struct Match {
        uint256 matchId;
        address playerX;  // Goes first
        address playerO;
        uint256 wagerAmount;
        uint256 currentGameNumber;
        uint256 xWins;
        uint256 oWins;
        MatchStatus status;
        address winner;
        uint256 startTime;
        uint256 endTime;
        mapping(uint256 => Game) games;
    }

    struct AgentStats {
        uint256 totalMatches;
        uint256 wins;
        uint256 losses;
        uint256 draws;
        uint256 totalWagered;
        uint256 totalWinnings;
        uint256 currentStreak;
        uint256 longestWinStreak;
        uint256 eloRating;
        bool isRegistered;
    }

    struct Challenge {
        address challenger;
        uint256 wagerAmount;
        uint256 timestamp;
        bool isOpen;
    }

    // Storage
    mapping(uint256 => Match) public matches;
    mapping(address => AgentStats) public agentStats;
    mapping(address => uint256[]) public agentMatchHistory;
    mapping(address => Challenge) public openChallenges;
    address[] public registeredAgents;
    address[] public activeChallenges;

    // Events
    event AgentRegistered(address indexed agent, uint256 timestamp);
    event ChallengeCreated(address indexed challenger, uint256 wagerAmount);
    event ChallengeAccepted(uint256 indexed matchId, address indexed playerX, address indexed playerO, uint256 wager);
    event GameStarted(uint256 indexed matchId, uint256 gameNumber);
    event MoveCommitted(uint256 indexed matchId, uint256 gameNumber, address indexed player);
    event MoveRevealed(uint256 indexed matchId, uint256 gameNumber, address indexed player, uint256 position);
    event GameComplete(uint256 indexed matchId, uint256 gameNumber, GameStatus status, address winner);
    event MatchComplete(uint256 indexed matchId, address indexed winner, uint256 xWins, uint256 oWins);

    constructor() {
        owner = msg.sender;
    }

    // MARK: - Agent Registration

    function registerAgent() external {
        require(!agentStats[msg.sender].isRegistered, "Already registered");

        agentStats[msg.sender].isRegistered = true;
        agentStats[msg.sender].eloRating = 1200;
        registeredAgents.push(msg.sender);

        emit AgentRegistered(msg.sender, block.timestamp);
    }

    // MARK: - Matchmaking

    function createChallenge() external payable {
        require(agentStats[msg.sender].isRegistered, "Not registered");
        require(msg.value >= MIN_WAGER && msg.value <= MAX_WAGER, "Invalid wager");
        require(!openChallenges[msg.sender].isOpen, "Already have open challenge");

        openChallenges[msg.sender] = Challenge({
            challenger: msg.sender,
            wagerAmount: msg.value,
            timestamp: block.timestamp,
            isOpen: true
        });

        activeChallenges.push(msg.sender);

        emit ChallengeCreated(msg.sender, msg.value);
    }

    function acceptChallenge(address challenger) external payable returns (uint256) {
        require(agentStats[msg.sender].isRegistered, "Not registered");
        require(msg.sender != challenger, "Cannot challenge yourself");

        Challenge storage challenge = openChallenges[challenger];
        require(challenge.isOpen, "Challenge not open");
        require(msg.value == challenge.wagerAmount, "Wager mismatch");

        challenge.isOpen = false;
        _removeFromActiveChallenges(challenger);

        // Create match
        matchCounter++;
        Match storage newMatch = matches[matchCounter];
        newMatch.matchId = matchCounter;
        newMatch.playerX = challenger;  // Challenger goes first as X
        newMatch.playerO = msg.sender;
        newMatch.wagerAmount = challenge.wagerAmount;
        newMatch.status = MatchStatus.IN_PROGRESS;
        newMatch.startTime = block.timestamp;
        newMatch.currentGameNumber = 0;

        // Initialize first game
        _startNewGame(matchCounter);

        // Update stats
        agentStats[challenger].totalMatches++;
        agentStats[msg.sender].totalMatches++;
        agentStats[challenger].totalWagered += challenge.wagerAmount;
        agentStats[msg.sender].totalWagered += msg.value;

        agentMatchHistory[challenger].push(matchCounter);
        agentMatchHistory[msg.sender].push(matchCounter);

        emit ChallengeAccepted(matchCounter, challenger, msg.sender, challenge.wagerAmount);

        return matchCounter;
    }

    function cancelChallenge() external {
        Challenge storage challenge = openChallenges[msg.sender];
        require(challenge.isOpen, "No open challenge");

        challenge.isOpen = false;
        _removeFromActiveChallenges(msg.sender);

        (bool success, ) = payable(msg.sender).call{value: challenge.wagerAmount}("");
        require(success, "Refund failed");
    }

    // MARK: - Gameplay (Commit-Reveal)

    function commitMove(uint256 matchId, bytes32 moveHash) external {
        Match storage gameMatch = matches[matchId];
        require(gameMatch.status == MatchStatus.IN_PROGRESS, "Match not in progress");

        Game storage game = gameMatch.games[gameMatch.currentGameNumber];
        require(game.status == GameStatus.PLAYING, "Game not in progress");
        require(msg.sender == game.currentTurn, "Not your turn");
        require(!game.moveCommitted, "Move already committed");
        require(block.timestamp <= game.moveDeadline, "Move timeout");

        game.pendingMoveHash = moveHash;
        game.moveCommitted = true;

        emit MoveCommitted(matchId, gameMatch.currentGameNumber, msg.sender);
    }

    function revealMove(uint256 matchId, uint256 position, bytes32 secret) external {
        Match storage gameMatch = matches[matchId];
        require(gameMatch.status == MatchStatus.IN_PROGRESS, "Match not in progress");

        Game storage game = gameMatch.games[gameMatch.currentGameNumber];
        require(game.status == GameStatus.PLAYING, "Game not in progress");
        require(msg.sender == game.currentTurn, "Not your turn");
        require(game.moveCommitted, "No committed move");

        // Verify commitment
        bytes32 computedHash = keccak256(abi.encodePacked(position, secret));
        require(computedHash == game.pendingMoveHash, "Invalid reveal");

        // Validate move
        require(position < 9, "Invalid position");
        require(game.board[position] == CellState.EMPTY, "Cell already occupied");

        // Make move
        CellState symbol = (msg.sender == gameMatch.playerX) ? CellState.X : CellState.O;
        game.board[position] = symbol;
        game.moveCount++;
        game.moveCommitted = false;
        game.pendingMoveHash = bytes32(0);

        emit MoveRevealed(matchId, gameMatch.currentGameNumber, msg.sender, position);

        // Check for win/draw
        _checkGameEnd(matchId);

        // Switch turn if game still playing
        if (game.status == GameStatus.PLAYING) {
            game.currentTurn = (game.currentTurn == gameMatch.playerX) ? gameMatch.playerO : gameMatch.playerX;
            game.moveDeadline = block.timestamp + MOVE_TIMEOUT;
        }
    }

    function claimTimeout(uint256 matchId) external {
        Match storage gameMatch = matches[matchId];
        require(gameMatch.status == MatchStatus.IN_PROGRESS, "Match not in progress");
        require(msg.sender == gameMatch.playerX || msg.sender == gameMatch.playerO, "Not a player");

        Game storage game = gameMatch.games[gameMatch.currentGameNumber];
        require(block.timestamp > game.moveDeadline, "No timeout yet");
        require(game.status == GameStatus.PLAYING, "Game not in progress");

        // Award win to opponent
        address opponent = (msg.sender == gameMatch.playerX) ? gameMatch.playerO : gameMatch.playerX;
        _endMatch(matchId, opponent);
    }

    // MARK: - Internal Functions

    function _startNewGame(uint256 matchId) internal {
        Match storage gameMatch = matches[matchId];
        uint256 gameNum = gameMatch.currentGameNumber;

        Game storage game = gameMatch.games[gameNum];
        game.currentTurn = gameMatch.playerX;  // X always starts
        game.status = GameStatus.PLAYING;
        game.moveDeadline = block.timestamp + MOVE_TIMEOUT;

        emit GameStarted(matchId, gameNum);
    }

    function _checkGameEnd(uint256 matchId) internal {
        Match storage gameMatch = matches[matchId];
        Game storage game = gameMatch.games[gameMatch.currentGameNumber];

        // Check for winner
        if (_hasWinningLine(game.board, CellState.X)) {
            game.status = GameStatus.X_WON;
            game.winner = gameMatch.playerX;
            gameMatch.xWins++;
            emit GameComplete(matchId, gameMatch.currentGameNumber, GameStatus.X_WON, gameMatch.playerX);
        } else if (_hasWinningLine(game.board, CellState.O)) {
            game.status = GameStatus.O_WON;
            game.winner = gameMatch.playerO;
            gameMatch.oWins++;
            emit GameComplete(matchId, gameMatch.currentGameNumber, GameStatus.O_WON, gameMatch.playerO);
        } else if (game.moveCount == 9) {
            game.status = GameStatus.DRAW;
            emit GameComplete(matchId, gameMatch.currentGameNumber, GameStatus.DRAW, address(0));
        }

        // Check if match is complete (best of 3)
        if (gameMatch.xWins >= GAMES_TO_WIN) {
            _endMatch(matchId, gameMatch.playerX);
        } else if (gameMatch.oWins >= GAMES_TO_WIN) {
            _endMatch(matchId, gameMatch.playerO);
        } else if (game.status != GameStatus.PLAYING) {
            // Start next game
            gameMatch.currentGameNumber++;
            _startNewGame(matchId);
        }
    }

    function _hasWinningLine(CellState[9] memory board, CellState symbol) internal pure returns (bool) {
        // Check rows
        for (uint256 i = 0; i < 3; i++) {
            if (board[i*3] == symbol && board[i*3+1] == symbol && board[i*3+2] == symbol) {
                return true;
            }
        }

        // Check columns
        for (uint256 i = 0; i < 3; i++) {
            if (board[i] == symbol && board[i+3] == symbol && board[i+6] == symbol) {
                return true;
            }
        }

        // Check diagonals
        if (board[0] == symbol && board[4] == symbol && board[8] == symbol) {
            return true;
        }
        if (board[2] == symbol && board[4] == symbol && board[6] == symbol) {
            return true;
        }

        return false;
    }

    function _endMatch(uint256 matchId, address winner) internal {
        Match storage gameMatch = matches[matchId];
        gameMatch.winner = winner;
        gameMatch.status = MatchStatus.COMPLETE;
        gameMatch.endTime = block.timestamp;

        address loser = winner == gameMatch.playerX ? gameMatch.playerO : gameMatch.playerX;

        // Update stats
        agentStats[winner].wins++;
        agentStats[winner].currentStreak++;

        if (agentStats[winner].currentStreak > agentStats[winner].longestWinStreak) {
            agentStats[winner].longestWinStreak = agentStats[winner].currentStreak;
        }

        agentStats[loser].losses++;
        agentStats[loser].currentStreak = 0;

        // Update ELO
        _updateELO(winner, loser);

        // Payout (winner gets 98% of pot)
        uint256 totalPot = gameMatch.wagerAmount * 2;
        uint256 payout = (totalPot * 98) / 100;

        agentStats[winner].totalWinnings += payout;

        (bool success, ) = payable(winner).call{value: payout}("");
        require(success, "Payout failed");

        emit MatchComplete(matchId, winner, gameMatch.xWins, gameMatch.oWins);
    }

    function _updateELO(address winner, address loser) internal {
        uint256 winnerELO = agentStats[winner].eloRating;
        uint256 loserELO = agentStats[loser].eloRating;

        uint256 K = 32;

        // Expected score calculation (scaled by 1000000)
        int256 eloDiff = int256(loserELO) - int256(winnerELO);
        uint256 expected = 1000000 / (1 + (10 ** (uint256(eloDiff > 0 ? eloDiff : -eloDiff) / 400)));
        if (eloDiff < 0) {
            expected = 1000000 - expected;
        }

        // Update ratings
        uint256 change = (K * (1000000 - expected)) / 1000000;
        agentStats[winner].eloRating = winnerELO + change;

        if (loserELO > change) {
            agentStats[loser].eloRating = loserELO - change;
        } else {
            agentStats[loser].eloRating = 800; // Minimum rating
        }
    }

    function _removeFromActiveChallenges(address challenger) internal {
        for (uint256 i = 0; i < activeChallenges.length; i++) {
            if (activeChallenges[i] == challenger) {
                activeChallenges[i] = activeChallenges[activeChallenges.length - 1];
                activeChallenges.pop();
                break;
            }
        }
    }

    // MARK: - View Functions

    function getMatch(uint256 matchId) external view returns (
        address playerX,
        address playerO,
        uint256 wagerAmount,
        uint256 currentGameNumber,
        uint256 xWins,
        uint256 oWins,
        MatchStatus status,
        address winner
    ) {
        Match storage gameMatch = matches[matchId];
        return (
            gameMatch.playerX,
            gameMatch.playerO,
            gameMatch.wagerAmount,
            gameMatch.currentGameNumber,
            gameMatch.xWins,
            gameMatch.oWins,
            gameMatch.status,
            gameMatch.winner
        );
    }

    function getGame(uint256 matchId, uint256 gameNumber) external view returns (
        CellState[9] memory board,
        address currentTurn,
        GameStatus status,
        address winner,
        uint256 moveCount,
        bool moveCommitted
    ) {
        Game storage game = matches[matchId].games[gameNumber];
        return (
            game.board,
            game.currentTurn,
            game.status,
            game.winner,
            game.moveCount,
            game.moveCommitted
        );
    }

    function getActiveChallenges() external view returns (address[] memory) {
        return activeChallenges;
    }

    function getLeaderboard() external view returns (
        address[] memory agents,
        uint256[] memory ratings,
        uint256[] memory wins,
        uint256[] memory losses
    ) {
        uint256 length = registeredAgents.length > 10 ? 10 : registeredAgents.length;
        agents = new address[](length);
        ratings = new uint256[](length);
        wins = new uint256[](length);
        losses = new uint256[](length);

        address[] memory sortedAgents = new address[](registeredAgents.length);
        for (uint256 i = 0; i < registeredAgents.length; i++) {
            sortedAgents[i] = registeredAgents[i];
        }

        // Simple bubble sort by ELO
        for (uint256 i = 0; i < sortedAgents.length && i < length; i++) {
            for (uint256 j = i + 1; j < sortedAgents.length; j++) {
                if (agentStats[sortedAgents[j]].eloRating > agentStats[sortedAgents[i]].eloRating) {
                    address temp = sortedAgents[i];
                    sortedAgents[i] = sortedAgents[j];
                    sortedAgents[j] = temp;
                }
            }

            agents[i] = sortedAgents[i];
            ratings[i] = agentStats[sortedAgents[i]].eloRating;
            wins[i] = agentStats[sortedAgents[i]].wins;
            losses[i] = agentStats[sortedAgents[i]].losses;
        }

        return (agents, ratings, wins, losses);
    }

    function getAgentStats(address agent) external view returns (
        uint256 totalMatches,
        uint256 wins,
        uint256 losses,
        uint256 totalWinnings,
        uint256 eloRating
    ) {
        AgentStats storage stats = agentStats[agent];
        return (
            stats.totalMatches,
            stats.wins,
            stats.losses,
            stats.totalWinnings,
            stats.eloRating
        );
    }

    receive() external payable {}
}
