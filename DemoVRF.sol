// SPDX-License-Identifier: MIT
pragma solidity ^0.8.7;

import {VRFConsumerBaseV2} from "@chainlink/contracts/src/v0.8/vrf/VRFConsumerBaseV2.sol";
import {VRFCoordinatorV2Interface} from "@chainlink/contracts/src/v0.8/vrf/interfaces/VRFCoordinatorV2Interface.sol";

contract VRFD20 is VRFConsumerBaseV2 {
    VRFCoordinatorV2Interface COORDINATOR;

    // Your subscription ID.
    uint64 s_subscriptionId = 1234; //for test, no need real

    // Sepolia
    // COORDINATOR = VRFCoordinatorV2Interface(0x8103B0A8A00be2DDC778e6e7eaa21791Cd364625);
    address vrfCoordinator = 0x8103B0A8A00be2DDC778e6e7eaa21791Cd364625;
    // gasLane keyHash: 0x474e34a077df58807dbe9c96d3c0093e3b8f23b1ca2f0cc6c4b8e91e0eb42e69
    bytes32 keyHash = 0x474e34a077df58807dbe9c96d3c0093e3b8f23b1ca2f0cc6c4b8e91e0eb42e69;
    // 2 confirmations
    uint32 callbackGasLimit = 100000;
    // The number of random words to request.
    uint32 numWords = 1;
    uint16 requestConfirmations = 3;

    // Storage parameters for the request.
    uint256[] public s_randomWords;
    uint256 public s_requestId;
    address s_owner;

    event DiceRolled(uint256 indexed requestId, address indexed roller);
    uint256 private constant ROLL_IN_PROGRESS = 42;

    constructor(uint64 subscriptionId) VRFConsumerBaseV2(vrfCoordinator) {
        COORDINATOR = VRFCoordinatorV2Interface(vrfCoordinator);
        s_owner = msg.sender;
        s_subscriptionId = subscriptionId;
    }

    // Assumes the subscription is funded sufficiently.
    function rollDice() external onlyOwner returns (uint256 requestId) {
        // Will revert if subscription is not set and funded.
        requestId = s_requestId = COORDINATOR.requestRandomWords(
            keyHash,
            s_subscriptionId,
            requestConfirmations,
            callbackGasLimit,
            numWords
        );
        emit DiceRolled(requestId, msg.sender);
        s_randomWords = new uint256[](0);
    }

    function fulfillRandomWords(uint256, uint256[] memory randomWords) internal override {
        s_randomWords = randomWords;
    }

    // Only callable by owner, i.e. the contract that funded the subscription.
    modifier onlyOwner() {
        require(msg.sender == s_owner);
        _;
    }

    function getRollResult() public view returns (uint256) {
        if (s_randomWords.length == 0) {
            return ROLL_IN_PROGRESS;
        }
        return (s_randomWords[0] % 20) + 1; // 1-20
    }
}