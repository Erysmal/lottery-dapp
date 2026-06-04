// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract  Voting{
	address public owner;

	struct Candidate {
		string name;
		uint voteCount;
	}

	Candidate[] public candidates;
	mapping(address => bool) public hasVoted;

	event Voted(address indexed voter, uint candidateIndex);

	constructor() {
		owner = msg.sender;
	}

	modifier onlyOwner() {
		require(msg.sender == owner, "Not the owner");
		_;
	}

	function addCandidate(string memory _name) public onlyOwner{
		candidates.push(Candidate(_name, 0));
	}

	function vote(uint _candidateIndex) public {
		require(!hasVoted[msg.sender], "Already Voted");
		require(_candidateIndex < candidates.length, "Invalid candidate");
		hasVoted[msg.sender] = true;
		candidates[_candidateIndex].voteCount += 1;
		emit Voted(msg.sender, _candidateIndex);
	}

	function getCandidate(uint _index) public view returns (string memory, uint){
		Candidate memory c = candidates[_index];
		return (c.name, c.voteCount);
	}

	function getCandidateCount() public view returns (uint){
		return candidates.length;
	}
}
