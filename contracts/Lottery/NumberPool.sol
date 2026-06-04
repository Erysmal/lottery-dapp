//SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

contract NumberPool {

	address public treasury;
	address public raffleEngine;
	address public owner;

	uint256[] public availableNumbers;
	uint256[] public drawnNumbers;
	mapping(address => uint256) public addressToNumber;

	constructor (){
		owner = msg.sender;
	for(uint256 i = 1; i <= 10; i++){
		availableNumbers.push(i);
	}
	}

	modifier onlyTreasury() {
		    require(msg.sender == treasury, "Only Treasury");
		        _;
	}

	modifier onlyRaffleEngine() {
		    require(msg.sender == raffleEngine, "Only RaffleEngine");
		        _;
	}

	function setTreasury(address _treasury) public {
		    require(msg.sender == owner, "Not owner");
		        treasury = _treasury;
	}

	function setRaffleEngine(address _raffleEngine) public {
		    require(msg.sender == owner, "Not owner");
		        raffleEngine = _raffleEngine;
	}

	function assignNumber(address playerAddress) public onlyTreasury {
		uint256 randomIndex = uint256(keccak256(abi.encodePacked(block.timestamp, playerAddress))) % availableNumbers.length;
		uint256 assignedNumber = availableNumbers[randomIndex];
		availableNumbers[randomIndex] = availableNumbers[availableNumbers.length-1];
		availableNumbers.pop();
		addressToNumber[playerAddress] = assignedNumber;
	}	

	function resetNumbers() public onlyRaffleEngine
	{
		delete availableNumbers;
		delete drawnNumbers;
		for(uint256 i = 1; i <= 10; i++)
		{
					            availableNumbers.push(i);
		}
	}

	function excludeDrawnNumber(uint256 drawnNum) public onlyRaffleEngine {
		drawnNumbers.push(drawnNum);
	}

	function isAlreadyDrawn(uint256 number) public view returns (bool){
		for (uint256 i = 0; i < drawnNumbers.length; i++){
			if(drawnNumbers[i] == number) return true;
		}
		return false;
	}
}
