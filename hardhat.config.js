import "@nomicfoundation/hardhat-ethers";

export default {
  solidity: "0.8.20",
  networks: {
    arc: {
      type: "http",
      url: "https://rpc.arc-testnet.com",
      chainId: 5042002,
      accounts: ["0xYOUR_PRIVATE_KEY"]
    }
  }
};
