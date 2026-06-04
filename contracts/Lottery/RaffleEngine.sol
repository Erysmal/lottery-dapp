//SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@chainlink/contracts/src/v0.8/vrf/dev/VRFConsumerBaseV2Plus.sol";
import "@chainlink/contracts/src/v0.8/vrf/dev/interfaces/IVRFCoordinatorV2Plus.sol";
import "@chainlink/contracts/src/v0.8/vrf/dev/libraries/VRFV2PlusClient.sol";
import "@chainlink/contracts/src/v0.8/automation/interfaces/AutomationCompatibleInterface.sol";

interface ITreasury 
{
	function payout(address winner) external;
	function players(uint256 index) external view returns (address);
	function getPlayersLength() external view returns (uint256);
}

interface INumberPool 
{
	function assignNumber(address playerAddress) external;
	function addressToNumber(address player) external view returns (uint256);
	function excludeDrawnNumber(uint256 drawnNum) external;
	function resetNumbers() external;
	function isAlreadyDrawn(uint256 number) external view returns (bool);
}

contract RaffleEngine is VRFConsumerBaseV2Plus, AutomationCompatibleInterface
{
	address public treasuryAddress;
	address public numberPoolAddress;

	enum RaffleState {open, close, pickWinner}
	RaffleState public raffleState;

	uint256 public playerCount;
	uint256 public constant MIN_PLAYERS = 3;
	uint256 public constant MAX_PLAYERS = 6;
	uint256 public roundStartTime;

	IVRFCoordinatorV2Plus public coordinator;
	bytes32 public keyHash;
	uint256 public subscriptionId;
	uint16 public requestConfirmations = 3;
	uint32 public callbackGasLimit = 250000;
	uint32 public numWords = 1;

	constructor (
		address _vrfCoordinator,
		address _treasuryAddress,
		address _numberPoolAddress,
		bytes32 _keyHash
	) VRFConsumerBaseV2Plus(_vrfCoordinator)
	{
		coordinator =  IVRFCoordinatorV2Plus(_vrfCoordinator); 
		treasuryAddress = _treasuryAddress;
		numberPoolAddress = _numberPoolAddress;
		keyHash = _keyHash;
		subscriptionId = 0;
		raffleState = RaffleState.open;
	}

	function setSubscriptionId(uint256 _subscriptionId) public {
		    subscriptionId = _subscriptionId;
	}
	function setCallbackGasLimit(uint32 _callbackGasLimit) external {
		require(msg.sender == owner(), "Not owner");
		callbackGasLimit = _callbackGasLimit;
	}

	function resetRound() external {
		require(msg.sender == treasuryAddress, "Only treasury can call this");
		playerCount = 0;
		raffleState = RaffleState.open;
		roundStartTime = 0;

		INumberPool numberPool = INumberPool(numberPoolAddress);
		numberPool.resetNumbers();
}


	function playerEntered() external
	{
		require(msg.sender == treasuryAddress, "Only treasury can call this");
		playerCount++;

		if(playerCount == MAX_PLAYERS)
		{
			startRound();
		} 
		else if(playerCount == MIN_PLAYERS)
		{
			startCountDown();
		}
	}

	function startCountDown() internal 
	{
		roundStartTime = block.timestamp;
	}

	function startRound () internal
	{
		raffleState = RaffleState.close;
		coordinator.requestRandomWords(
			VRFV2PlusClient.RandomWordsRequest({
			keyHash: keyHash,
			subId: subscriptionId,
			requestConfirmations: requestConfirmations,
			callbackGasLimit: callbackGasLimit,
			numWords:numWords,
			extraArgs: VRFV2PlusClient._argsToBytes(VRFV2PlusClient.ExtraArgsV1({nativePayment: false})
	   )
		})
		);
	}

	function checkUpkeep(bytes calldata checkData) external view override returns (bool upkeepNeeded, bytes memory performData)
	{
		upkeepNeeded = (
			block.timestamp >= roundStartTime + 30 minutes && 
			raffleState == RaffleState.open && 
			playerCount >= MIN_PLAYERS
		);
		performData = checkData;
	}

	function performUpkeep(bytes calldata performData) external override 
	{
		require(block.timestamp >= roundStartTime + 30 minutes, "Too early");
		require(raffleState != RaffleState.close, "Round already Started");
		require(playerCount >= MIN_PLAYERS,"Not enough players");
		startRound();
	}

	function fulfillRandomWords(uint256 requestId, uint256[] calldata randomWords) internal override
	{
		uint256 drawnNumber = (randomWords[0] % 10) + 1;

		ITreasury  treasury = ITreasury(treasuryAddress);
		INumberPool numberPool = INumberPool(numberPoolAddress);

		if(numberPool.isAlreadyDrawn(drawnNumber))
		{
			 raffleState = RaffleState.open;
			return;
		}

		uint256 playersLength = treasury.getPlayersLength();

		for(uint256 i = 0; i < playersLength; i++)
		{
			address player = treasury.players(i);
			if (drawnNumber == numberPool.addressToNumber(player))
			{
				raffleState = RaffleState.pickWinner;
				treasury.payout(player);
				numberPool.resetNumbers();
				playerCount = 0;
				raffleState = RaffleState.open;
				return;
			}
		}
		raffleState = RaffleState.open;

	}
}
