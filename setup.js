const { ethers } = require('ethers');

const RPC = 'https://eth-sepolia.g.alchemy.com/v2/M-UJ7aHuWr9SuO34gBJ_Y';
const PRIVATE_KEY = '44859ec0835ebbc0577733c6cf0e32d3273bbfa4f87cb67b142e2d81f3bc027f';

const NUMBERPOOL_ADDRESS = '0x39f755342306060493e5d0f1eabcb5f07bce2cc6';
const TREASURY_ADDRESS = '0x83ef371241200d00fa76287ae994ae8a8f45532c';
const RAFFLE_ENGINE_ADDRESS = '0xd64e6254d57e8ff7b9a3ffbda5a40191acba2809';
const SUB_ID = '74444305289847315267543845816132524509724315526705432070459534156700468990885';

const numberPoolAbi = [
	  'function setTreasury(address) public',
	  'function setRaffleEngine(address) public'
];
const raffleEngineAbi = ['function setSubscriptionId(uint256) public'];

async function main() {
	  const provider = new ethers.providers.JsonRpcProvider(RPC);
	  const wallet = new ethers.Wallet(PRIVATE_KEY, provider);

	  const numberPool = new ethers.Contract(NUMBERPOOL_ADDRESS, numberPoolAbi, wallet);
	  const raffleEngine = new ethers.Contract(RAFFLE_ENGINE_ADDRESS, raffleEngineAbi, wallet);

	  const tx1 = await numberPool.setTreasury(TREASURY_ADDRESS);
	  await tx1.wait();
	  console.log('Treasury set on NumberPool');

	  const tx2 = await numberPool.setRaffleEngine(RAFFLE_ENGINE_ADDRESS);
	  await tx2.wait();
	  console.log('RaffleEngine set on NumberPool');

	  const tx3 = await raffleEngine.setSubscriptionId(SUB_ID);
	  await tx3.wait();
	  console.log('SubscriptionId set on RaffleEngine');

	  console.log('\nSetup complete. Next steps:');
	  console.log('1. Add RaffleEngine as VRF consumer on Chainlink dashboard');
	  console.log('2. Register RaffleEngine with Chainlink Automation');
	  console.log('3. Run test-lottery.js');
}

main().catch(console.error);
