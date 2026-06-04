// SPDX:X-License-Identifier: MIT

pragma solidity ^0.8.24;

import "./GameMath.sol";

interface IRaffleEngine{
	function playerEntered() external;
	function resetRound() external;
}
interface INumberPool{
	function assignNumber(address playerAddress) external;
	function resetNumbers() external;
}

contract Treasury {

	address public owner;
	uint256 public entryFee;
	uint256 public waitingStartTime;
	address public numberPoolAddress;
	address public gameMathAddress;
	address public raffleEngineAddress;
	address[] public players;

	mapping(address => bool)public hasEntered;
	mapping(address => uint256)public playerPaid;
	mapping(address => bool)public hasWithdrawn;
	constructor(address _numberPoolAddress, address _gameMathAddress){
		owner = msg.sender;
		entryFee = 0.01 ether;
		numberPoolAddress = _numberPoolAddress;
		gameMathAddress = _gameMathAddress;
	}

	modifier onlyOwner()
	{
		require(msg.sender == owner, "Not Owner");
		_;
	}

	function setRaffleEngine(address _raffleEngineAddress) public onlyOwner{
		raffleEngineAddress = _raffleEngineAddress;
	}

	function enter() public payable{
		address playerAddy = msg.sender;

		require(msg.value == entryFee, "Wrong entry fee");
		require(!hasEntered[playerAddy], "Already Entered");
		require(raffleEngineAddress != address(0), "RaffleEngine not set");

		if(players.length == 0){
			waitingStartTime = block.timestamp;
		}
		hasEntered[playerAddy] = true;
		playerPaid[playerAddy] = msg.value;
		players.push(playerAddy);

		INumberPool numberPool = INumberPool(numberPoolAddress);
		numberPool.assignNumber(playerAddy);

		IRaffleEngine raffleEngine = IRaffleEngine(raffleEngineAddress);
		raffleEngine.playerEntered();
	}
	function getPlayersLength() public view returns (uint256) {
		    return players.length;
	}

	function refund() public {
		for(uint256 i = 0; i < players.length; i++){
			(bool success, ) = payable(players[i]).call{value: entryFee}("");
			require(success, "Transfer failed");
			hasEntered[players[i]] = false;
			playerPaid[players[i]] = 0;
		}
		players = new address[](0);

		IRaffleEngine raffleEngine = IRaffleEngine(raffleEngineAddress);

		raffleEngine.resetRound();
	}

	function withdraw() public {
		address player = msg.sender;

		require(block.timestamp >= waitingStartTime + 2 hours + 30 minutes, "Too early to withdraw");
		require(hasEntered[player], "Not a player");
		require(!hasWithdrawn[player],"Already withdrawn");

		hasWithdrawn[player] = true;
		hasEntered[player] = false;
		playerPaid[player] = 0;

		(bool success, ) = payable(player).call{value: entryFee}("");
		require(success, "Transfer failed");
	}

	function payout(address winner)public{
		require(msg.sender == raffleEngineAddress, "Only RaffleEngine can call this");

		uint256 totalPrizePool = entryFee * players.length;
		uint256 feePercent = 500;

		GameMath gameMath = GameMath(gameMathAddress);
		uint256 feeAmount = gameMath.calculateFee(totalPrizePool, feePercent);
		uint256 winnerPayout = gameMath.calculateWinnerPayout(totalPrizePool, feeAmount);
		(bool success, ) = payable(winner).call{value: winnerPayout}("");
		require(success, "payment unsuccessful");

		for(uint256 i = 0; i < players.length; i++)
		{
			hasEntered[players[i]] = false;
			hasWithdrawn[players[i]] = false;
			playerPaid[players[i]] = 0;
		}
		players = new address[](0);
	}
}
