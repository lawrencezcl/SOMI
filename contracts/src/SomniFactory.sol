// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import "@openzeppelin/contracts/utils/Pausable.sol";

/**
 * @title ISomniPair
 * @notice Interface for SomniSwap pair contracts
 */
interface ISomniPair {
    function initialize(
        address _token0,
        address _token1,
        bool _isStable,
        uint256 _fee,
        uint256 _amplification
    ) external;
    
    function token0() external view returns (address);
    function token1() external view returns (address);
    function isStable() external view returns (bool);
    function fee() external view returns (uint256);
    function amplification() external view returns (uint256);
    function getReserves() external view returns (uint112 reserve0, uint112 reserve1, uint32 blockTimestampLast);
}

/**
 * @title SomniFactory
 * @notice Factory contract for creating and managing SomniSwap pairs
 * @dev Creates pairs using CREATE2 for deterministic addresses
 */
contract SomniFactory is Ownable, ReentrancyGuard, Pausable {
    
    // Events
    event PairCreated(
        address indexed token0,
        address indexed token1,
        address pair,
        bool isStable,
        uint256 fee,
        uint256 amplification,
        uint256 allPairsLength
    );
    
    event FeeToSet(address indexed feeTo);
    event FeeToSetterSet(address indexed feeToSetter);
    event PairImplementationSet(address indexed implementation, bool isStable);
    event DefaultFeeSet(uint256 fee, bool isStable);
    event PairFeeSet(address indexed pair, uint256 fee);
    event ProtocolFeeSet(uint256 protocolFee);

    // Errors
    error SomniFactory__IdenticalAddresses();
    error SomniFactory__ZeroAddress();
    error SomniFactory__PairExists();
    error SomniFactory__InvalidFee();
    error SomniFactory__InvalidAmplification();
    error SomniFactory__Unauthorized();
    error SomniFactory__InvalidImplementation();

    // Constants
    uint256 public constant MAX_FEE = 1000; // 10%
    uint256 public constant MAX_PROTOCOL_FEE = 500; // 5%
    uint256 public constant MAX_AMPLIFICATION = 10000;

    // State variables
    address public feeTo;
    address public feeToSetter;
    
    // Pair implementations
    address public volatilePairImplementation;
    address public stablePairImplementation;
    
    // Default fees (in basis points)
    uint256 public defaultVolatileFee = 30; // 0.3%
    uint256 public defaultStableFee = 5;    // 0.05%
    
    // Protocol fee (percentage of swap fees)
    uint256 public protocolFee = 0; // 0% initially
    
    // Mapping from token pair to pair address
    mapping(address => mapping(address => mapping(bool => address))) public getPair;
    
    // Array of all created pairs
    address[] public allPairs;
    
    // Mapping from pair to custom fees
    mapping(address => uint256) public pairFees;

    constructor(
        address _volatilePairImplementation,
        address _stablePairImplementation
    ) Ownable(msg.sender) {
        if (_volatilePairImplementation == address(0) || _stablePairImplementation == address(0)) {
            revert SomniFactory__ZeroAddress();
        }
        
        volatilePairImplementation = _volatilePairImplementation;
        stablePairImplementation = _stablePairImplementation;
        feeToSetter = msg.sender;
        
        emit PairImplementationSet(_volatilePairImplementation, false);
        emit PairImplementationSet(_stablePairImplementation, true);
    }

    /**
     * @notice Returns the total number of pairs created
     */
    function allPairsLength() external view returns (uint256) {
        return allPairs.length;
    }

    /**
     * @notice Creates a new pair for the given tokens
     * @param tokenA First token address
     * @param tokenB Second token address
     * @param isStable Whether this is a stable pair (true) or volatile pair (false)
     * @param amplification Amplification parameter for stable pairs (ignored for volatile)
     * @return pair Address of the created pair
     */
    function createPair(
        address tokenA,
        address tokenB,
        bool isStable,
        uint256 amplification
    ) external nonReentrant whenNotPaused returns (address pair) {
        if (tokenA == tokenB) revert SomniFactory__IdenticalAddresses();
        
        (address token0, address token1) = tokenA < tokenB ? (tokenA, tokenB) : (tokenB, tokenA);
        if (token0 == address(0)) revert SomniFactory__ZeroAddress();
        if (getPair[token0][token1][isStable] != address(0)) revert SomniFactory__PairExists();
        
        // Validate amplification for stable pairs
        if (isStable && (amplification == 0 || amplification > MAX_AMPLIFICATION)) {
            revert SomniFactory__InvalidAmplification();
        }
        
        // Get implementation and default fee
        address implementation = isStable ? stablePairImplementation : volatilePairImplementation;
        uint256 fee = isStable ? defaultStableFee : defaultVolatileFee;
        
        // Create pair using CREATE2
        bytes32 salt = keccak256(abi.encodePacked(token0, token1, isStable));
        pair = _deployPair(implementation, salt);
        
        // Initialize the pair
        ISomniPair(pair).initialize(token0, token1, isStable, fee, amplification);
        
        // Update mappings
        getPair[token0][token1][isStable] = pair;
        getPair[token1][token0][isStable] = pair;
        allPairs.push(pair);
        
        emit PairCreated(token0, token1, pair, isStable, fee, amplification, allPairs.length);
    }

    /**
     * @notice Deploys a new pair contract using CREATE2
     * @param implementation Implementation contract address
     * @param salt Salt for CREATE2
     * @return pair Address of deployed pair
     */
    function _deployPair(address implementation, bytes32 salt) internal returns (address pair) {
        bytes memory bytecode = abi.encodePacked(
            hex"3d602d80600a3d3981f3363d3d373d3d3d363d73",
            implementation,
            hex"5af43d82803e903d91602b57fd5bf3"
        );
        
        assembly {
            pair := create2(0, add(bytecode, 0x20), mload(bytecode), salt)
        }
        
        if (pair == address(0)) revert SomniFactory__InvalidImplementation();
    }

    /**
     * @notice Sets the address to receive protocol fees
     * @param _feeTo Address to receive fees
     */
    function setFeeTo(address _feeTo) external {
        if (msg.sender != feeToSetter) revert SomniFactory__Unauthorized();
        feeTo = _feeTo;
        emit FeeToSet(_feeTo);
    }

    /**
     * @notice Sets the address that can change feeTo
     * @param _feeToSetter New fee setter address
     */
    function setFeeToSetter(address _feeToSetter) external {
        if (msg.sender != feeToSetter) revert SomniFactory__Unauthorized();
        feeToSetter = _feeToSetter;
        emit FeeToSetterSet(_feeToSetter);
    }

    /**
     * @notice Sets default fee for pool type
     * @param fee Fee in basis points
     * @param isStable Whether setting stable or volatile fee
     */
    function setDefaultFee(uint256 fee, bool isStable) external onlyOwner {
        if (fee > MAX_FEE) revert SomniFactory__InvalidFee();
        
        if (isStable) {
            defaultStableFee = fee;
        } else {
            defaultVolatileFee = fee;
        }
        
        emit DefaultFeeSet(fee, isStable);
    }

    /**
     * @notice Sets custom fee for a specific pair
     * @param pair Pair address
     * @param fee Fee in basis points
     */
    function setPairFee(address pair, uint256 fee) external onlyOwner {
        if (fee > MAX_FEE) revert SomniFactory__InvalidFee();
        pairFees[pair] = fee;
        emit PairFeeSet(pair, fee);
    }

    /**
     * @notice Sets protocol fee percentage
     * @param _protocolFee Protocol fee in basis points
     */
    function setProtocolFee(uint256 _protocolFee) external onlyOwner {
        if (_protocolFee > MAX_PROTOCOL_FEE) revert SomniFactory__InvalidFee();
        protocolFee = _protocolFee;
        emit ProtocolFeeSet(_protocolFee);
    }

    /**
     * @notice Updates pair implementation contracts
     * @param implementation New implementation address
     * @param isStable Whether this is for stable or volatile pairs
     */
    function setPairImplementation(address implementation, bool isStable) external onlyOwner {
        if (implementation == address(0)) revert SomniFactory__ZeroAddress();
        
        if (isStable) {
            stablePairImplementation = implementation;
        } else {
            volatilePairImplementation = implementation;
        }
        
        emit PairImplementationSet(implementation, isStable);
    }

    /**
     * @notice Gets the effective fee for a pair
     * @param pair Pair address
     * @return fee Effective fee in basis points
     */
    function getEffectiveFee(address pair) external view returns (uint256 fee) {
        fee = pairFees[pair];
        if (fee == 0) {
            bool isStable = ISomniPair(pair).isStable();
            fee = isStable ? defaultStableFee : defaultVolatileFee;
        }
    }

    /**
     * @notice Predicts the address of a pair before creation
     * @param tokenA First token
     * @param tokenB Second token  
     * @param isStable Whether stable or volatile pair
     * @return pair Predicted pair address
     */
    function predictPairAddress(
        address tokenA,
        address tokenB,
        bool isStable
    ) external view returns (address pair) {
        (address token0, address token1) = tokenA < tokenB ? (tokenA, tokenB) : (tokenB, tokenA);
        bytes32 salt = keccak256(abi.encodePacked(token0, token1, isStable));
        address implementation = isStable ? stablePairImplementation : volatilePairImplementation;
        
        bytes32 hash = keccak256(abi.encodePacked(
            bytes1(0xff),
            address(this),
            salt,
            keccak256(abi.encodePacked(
                hex"3d602d80600a3d3981f3363d3d373d3d3d363d73",
                implementation,
                hex"5af43d82803e903d91602b57fd5bf3"
            ))
        ));
        
        pair = address(uint160(uint256(hash)));
    }

    /**
     * @notice Emergency pause function
     */
    function pause() external onlyOwner {
        _pause();
    }

    /**
     * @notice Unpause function
     */
    function unpause() external onlyOwner {
        _unpause();
    }
}