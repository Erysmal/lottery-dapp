// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract SimpleStorage {

	address public owner;
	uint private storedNumber;
	string private storedText;

	event NumberUpdated(address indexed by, uint oldNumber, uint newNumber);
	event TextUpdated(address indexed by, string newText);

	constructor (){
		owner = msg.sender;
	}

	modifier onlyOwner(){
		require(msg.sender == owner, "Not the owner");
		_;
	}

	function setNumber(uint _number) public onlyOwner{
		uint old = storedNumber;
		storedNumber = _number;
		emit NumberUpdated(msg.sender, old, _number);
	}

	function getNumber() public view returns (uint){
		return storedNumber;
	}

	function setText(string memory _text) public onlyOwner {
		storedText = _text;
		emit TextUpdated(msg.sender, _text);
	}

	function getText() public view returns (string memory){
		return storedText;
	}
}
