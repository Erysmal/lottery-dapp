# Decentralized Lottery dApp

A fully on-chain lottery system deployed on Ethereum Sepolia testnet, built with Solidity, Hardhat, and Chainlink.

## Contracts

- **GameMath** - Handles number validation and game logic
- **NumberPool** - Manages the pool of available lottery numbers
- **Treasury** - Handles player registration, funds, and payouts
- **RaffleEngine** - Core engine integrating Chainlink VRF v2.5 for provably fair randomness and Chainlink Automation for trustless round execution

## Deployed Addresses (Sepolia)

- GameMath: `0x569b9052275013900f8c20d853586fc6df8ad63c`
- NumberPool: `0x39f755342306060493e5d0f1eabcb5f07bce2cc6`
- Treasury: `0x83ef371241200d00fa76287ae994ae8a8f45532c`
- RaffleEngine: `0xd64e6254d57e8ff7b9a3ffbda5a40191acba2809`

## Tech Stack

- Solidity 0.8.24
- Hardhat
- ethers.js v5
- Chainlink VRF v2.5
- Chainlink Automation

## Built entirely on Android using Termux
