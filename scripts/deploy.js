const { ethers } = require("hardhat");

async function main()
{
	const [deployer] = await ethers.getSigners();
	console.log("Deploying with Account:", deployer.address);

	// 1.Deploy GameMath
	
	const GameMath = await ethers.getContractFactory("GameMath");
	const gameMath = await GameMath.deploy();
	await gameMath.deployed();
	console.log("GameMath deployed to:", gameMath.address);

	// 2. Deploy NumberPool
	const NumberPool = await ethers.getContractFactory("NumberPool");
	const numberPool = await NumberPool.deploy();
	await numberPool.deployed();
	console.log("NumberPool deployed to:", numberPool.address );

	// 3. Deploy Treasury
	const Treasury = await ethers.getContractFactory("Treasury");
	const treasury = await Treasury.deploy(numberPool.address, gameMath.address);
	await treasury.deployed();
	console.log("Treasury deployed to:", treasury.address);

	// Deploy raffleEngine
	// Sepolia VRF values
	
	const vrfCoordinator = "0x9DdfaCa8183c41ad55329BdeeD9F6A8d53168B1B";
	const keyHash = "0x787d74caea10b2b357790d5b5247c2f63d1d91572a9846f780606e4d953677ae";

	const RaffleEngine = await ethers.getContractFactory("RaffleEngine");
	const raffleEngine = await RaffleEngine.deploy(
		vrfCoordinator,
		treasury.address,
		numberPool.address,
		keyHash
	);

	await raffleEngine.deployed();
	console.log("RaffleEngine deployed to:", raffleEngine.address);

	// 5. Link RaffleEngine to Treasury
	
	await treasury.setRaffleEngine(raffleEngine.address);
	console.log("RaffleEngine linked to Treasury");
}
	main ()
	.then(() => process.exit(0))
	.catch((error) => {
		console.error(error);
		process.exit(1);
	  });
