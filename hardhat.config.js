require("@nomiclabs/hardhat-ethers");
require("@nomiclabs/hardhat-etherscan");

module.exports = {
  solidity: "0.8.24",
  networks: {
    sepolia: {
      url: "https://eth-sepolia.g.alchemy.com/v2/M-UJ7aHuWr9SuO34gBJ_Y",
      accounts: ["44859ec0835ebbc0577733c6cf0e32d3273bbfa4f87cb67b142e2d81f3bc027f"]
    }
  },
  etherscan: {
    apiKey: "BMG73717Y5Z94N5ET5VP9CTC51B2HV41J4"
  }
};
