const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("Token", function () {
  it("Should set name, symbol and supply on deploy", async function () {
    const Contract = await ethers.getContractFactory("Token");
    const contract = await Contract.deploy("AmehToken", "AMH", 1000);

    expect(await contract.name()).to.equal("AmehToken");
    expect(await contract.symbol()).to.equal("AMH");
  });

  it("Should give all tokens to owner on deploy", async function () {
    const Contract = await ethers.getContractFactory("Token");
    const contract = await Contract.deploy("AmehToken", "AMH", 1000);

    const [owner] = await ethers.getSigners();
    const balance = await contract.balanceOf(owner.address);
	  expect(balance.toString()).to.equal("180000");
  });

  it("Should transfer tokens", async function () {
    const Contract = await ethers.getContractFactory("Token");
    const contract = await Contract.deploy("AmehToken", "AMH", 1000);

    const [owner, user] = await ethers.getSigners();
    await contract.transfer(user.address, 100);

    const balance = await contract.balanceOf(user.address);
    expect(balance.toString()).to.equal("100");
  });

  it("Should approve and transferFrom", async function () {
    const Contract = await ethers.getContractFactory("Token");
    const contract = await Contract.deploy("AmehToken", "AMH", 1000);

    const [owner, spender] = await ethers.getSigners();

    await contract.approve(spender.address, 500);
    await contract.connect(spender).transferFrom(owner.address, spender.address, 500);

    const balance = await contract.balanceOf(spender.address);
    expect(balance.toString()).to.equal("500");
  });
});
