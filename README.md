Blockchain-Based 2FA Registry

Overview
This is the core smart contract for a Web3 two-factor authentication (2FA) system. It replaces traditional, vulnerable SMS codes with cryptographic wallet signatures. Once deployed, this contract acts as a secure, decentralized database that links a user's ID to their Web3 wallet address.

Key Features
- SIM-swap proof: Authentication relies on private keys, entirely eliminating phone number vulnerabilities.
- Gasless logins: Users do not pay gas fees to log in. They simply sign an off-chain message, which is mathematically verified by the backend.
- Meta-transactions (relayer pattern): The contract is designed so the application owner (relayer) can pay the one-time registration gas fee on behalf of the user, ensuring a smooth, Web2-like user experience.
- Highly gas optimized: Uses a `bytes32` minimal hash to store user IDs, which is the cheapest data type in the Ethereum Virtual Machine (EVM).

How It Works

1. Registration (On-Chain)

- The user requests to link their wallet to their account.
- The frontend prompts the user to sign their hashed user ID using MetaMask.
- The backend (relayer) receives this signature and submits it to the `registerUser` function in this contract, paying the small deployment gas fee.
- The contract mathematically recovers the user's address from the signature and maps it to the hashed user ID.

2. Authentication (Off-Chain)

- The user attempts to log in.
- The server generates a random string (nonce).
- The user signs the nonce using MetaMask at zero gas cost.
- The server calls `getWallet` on this contract to find the registered address and verifies if it matches the signature.

Smart Contract Details

- Language: Solidity `^0.8.20`
- Dependencies: OpenZeppelin contracts (`ECDSA`, `MessageHashUtils`)
- Network:** Sepolia testnet (or any EVM-compatible chain)

Main Functions

- `registerUser(bytes32 _userIdHash, bytes memory _signature)`: Recovers the signer's address and saves it to the blockchain.
- `getWallet(bytes32 _userIdHash)`: A free, read-only function that returns the wallet address linked to a specific user hash.
- `withdraw()`: An emergency function for the contract owner to pull out any accidentally deposited ETH.

Development Setup

This contract was written and compiled using Remix IDE. To interact with it in a full-stack environment:
- Deploy via Remix using Injected Provider (MetaMask).
- Copy the resulting contract address and ABI.
- Use `ethers.js` in your VS Code backend to connect to the contract.