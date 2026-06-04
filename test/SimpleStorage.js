const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("SimpleStorage", function () {
  it("Should set and get a number", async function () {
    const Contract = await ethers.getContractFactory("SimpleStorage");
    const contract = await Contract.deploy();

    await contract.setNumber(42);
    const number = await contract.getNumber();
    expect(number.toString()).to.equal("42");
  });

  it("Should set and get text", async function () {
    const Contract = await ethers.getContractFactory("SimpleStorage");
    const contract = await Contract.deploy();

    await contract.setText("Hello Blockchain");
    const text = await contract.getText();
    expect(text).to.equal("Hello Blockchain");
  });

  it("Should reject non owner from setting number", async function () {
    const Contract = await ethers.getContractFactory("SimpleStorage");
    const contract = await Contract.deploy();

    const [owner, user] = await ethers.getSigners();

    try {
      await contract.connect(user).setNumber(42);
      expect.fail("Should have reverted");
    } catch (e) {
      expect(e.message).to.include("Not the owner");
    }
  });
});
