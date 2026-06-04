const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("Voting", function () {
  it("Should add candidates", async function () {
    const Contract = await ethers.getContractFactory("Voting");
    const contract = await Contract.deploy();

    await contract.addCandidate("Alice");
    await contract.addCandidate("Bob");

    const count = await contract.getCandidateCount();
    expect(count.toString()).to.equal("2");
  });

  it("Should allow voting", async function () {
    const Contract = await ethers.getContractFactory("Voting");
    const contract = await Contract.deploy();

    await contract.addCandidate("Alice");
    await contract.vote(0);

    const candidate = await contract.getCandidate(0);
    expect(candidate[0]).to.equal("Alice");
    expect(candidate[1].toString()).to.equal("1");
  });

  it("Should block double voting", async function () {
    const Contract = await ethers.getContractFactory("Voting");
    const contract = await Contract.deploy();

    await contract.addCandidate("Alice");
    await contract.vote(0);

    try {
      await contract.vote(0);
      expect.fail("Should have reverted");
    } catch (e) {
      expect(e.toString()).to.include("VM Exception");
    }
  });
});
