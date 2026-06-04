const { ethers } = require('ethers');

const RPC = 'https://eth-sepolia.g.alchemy.com/v2/M-UJ7aHuWr9SuO34gBJ_Y';

const PRIVATE_KEYS = [
  '44859ec0835ebbc0577733c6cf0e32d3273bbfa4f87cb67b142e2d81f3bc027f',
  '6d79276976cdb93f5dfbb66ad41e865eacaaa416c35689878883e5e8e2158685',
  '8a940daa2a4f8f551a6dd47a29f12cfb8c3a63d9c019f40a5e19498089133b4e',
];

const TREASURY_ADDRESS = '0x83ef371241200d00fa76287ae994ae8a8f45532c';
const RAFFLE_ENGINE_ADDRESS = '0xd64e6254d57e8ff7b9a3ffbda5a40191acba2809';

const treasuryAbi = [
  'function enter() public payable',
  'function players(uint256) public view returns (address)',
  'function hasEntered(address) public view returns (bool)',
  'function entryFee() public view returns (uint256)',
];

const raffleEngineAbi = [
  'function playerCount() public view returns (uint256)',
  'function raffleState() public view returns (uint8)',
  'function checkUpkeep(bytes calldata) external view returns (bool, bytes memory)',
  'function roundStartTime() public view returns (uint256)',
];

async function main() {
  const provider = new ethers.providers.JsonRpcProvider(RPC);
  const wallets = PRIVATE_KEYS.map(key => new ethers.Wallet(key, provider));

  const treasury = new ethers.Contract(TREASURY_ADDRESS, treasuryAbi, wallets[0]);
  const raffleEngine = new ethers.Contract(RAFFLE_ENGINE_ADDRESS, raffleEngineAbi, wallets[0]);

  const entryFee = await treasury.entryFee();
  console.log('Entry fee:', ethers.utils.formatEther(entryFee), 'ETH');

  for (let i = 0; i < wallets.length; i++) {
    const bal = await provider.getBalance(wallets[i].address);
    console.log(`Wallet ${i + 1} (${wallets[i].address}): ${ethers.utils.formatEther(bal)} ETH`);
  }

  for (let i = 0; i < wallets.length; i++) {
    const walletTreasury = treasury.connect(wallets[i]);

    const alreadyEntered = await treasury.hasEntered(wallets[i].address);
    if (alreadyEntered) {
      console.log(`Wallet ${i + 1} already entered — skipping`);
      continue;
    }

    console.log(`\nWallet ${i + 1} entering...`);
	  const tx = await walletTreasury.enter({ value: entryFee, gasLimit: 300000 });
    await tx.wait();
    console.log(`Wallet ${i + 1} entered. Tx: ${tx.hash}`);
  }

  const playerCount = await raffleEngine.playerCount();
  const raffleState = await raffleEngine.raffleState();
  const roundStartTime = await raffleEngine.roundStartTime();

  console.log('\n--- RaffleEngine State ---');
  console.log('Player count:', playerCount.toString());
  console.log('Raffle state:', raffleState === 0 ? 'open' : raffleState === 1 ? 'close' : 'pickWinner');
  console.log('Round start time:', new Date(roundStartTime.toNumber() * 1000).toLocaleTimeString());

  const [upkeepNeeded] = await raffleEngine.checkUpkeep('0x');
  console.log('Upkeep needed:', upkeepNeeded);

  if (!upkeepNeeded) {
    const now = Math.floor(Date.now() / 1000);
    const remaining = (roundStartTime.toNumber() + 30 * 60) - now;
    if (remaining > 0) {
      console.log(`Upkeep will be ready in ${Math.ceil(remaining / 60)} minutes`);
    }
  }

  console.log('\nDone. Watch Chainlink Automation dashboard for upkeep and VRF callback.');
}

main().catch(console.error);
