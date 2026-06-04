// SPDX-LICENSE-IDENTIFIER: MIT
pragma solidity ^0.8.24;

contract GameMath{

	function calculateFee(uint256 totalPrizePool,uint256 feePercent) public pure returns (uint256){

		uint256 feeAmount = (totalPrizePool * feePercent / 1000);
		return feeAmount;
		
	}

	function calculateWinnerPayout(uint256 totalPrizePool, uint256 feeAmount) public pure returns (uint256){
		uint256 winnerPayout = (totalPrizePool - feeAmount);
		return winnerPayout;
	}
}
