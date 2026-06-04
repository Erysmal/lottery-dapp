// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract Token {
	string public name;
	string public symbol;
	uint public totalSupply;
	uint public decimals;

	address public owner;

	mapping(address => uint) public balanceOf;
	mapping(address => mapping(address => uint)) public allowance;

	event Transfer(address indexed from, address indexed to, uint amount);
	event Approval(address indexed owner, address indexed spender, uint amount);

	constructor (string memory _name, string memory _symbol, uint _supply){
		name = _name;
		symbol = _symbol;
		decimals = 18;
		totalSupply = _supply * 10 * decimals;
		owner = msg.sender;
		balanceOf[msg.sender] = totalSupply;
	}

	function transfer(address _to, uint _amount) public returns (bool){
		require(balanceOf[msg.sender] >= _amount, "Insufficient balance");
		balanceOf[_to] += _amount;
		emit Transfer(msg.sender, _to, _amount);
		return true;
	}

	function approve(address _spender, uint _amount)public returns (bool){
		allowance[msg.sender][_spender] = _amount;
		emit Approval(msg.sender, _spender, _amount);
		return true;
	}

	function transferFrom(address _from, address _to, uint _amount) public returns (bool) {
		require(balanceOf[_from] >= _amount, "Insufficient balance");
		require(allowance[_from][msg.sender] >= _amount, "Allowance Exceeded");
		allowance[_from][msg.sender] -= _amount;
		balanceOf[_from] -= _amount;
		balanceOf[_to] += _amount;

		emit Transfer(_from, _to, _amount);
		return true;
	}

}
