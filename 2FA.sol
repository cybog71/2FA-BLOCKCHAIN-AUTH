// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import "@openzeppelin/contracts/utils/cryptography/MessageHashUtils.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";

contract Blockchain2FA is ReentrancyGuard {
    using ECDSA for bytes32;
    using MessageHashUtils for bytes32;

    address public owner;
    mapping(bytes32 => address) public userWallets;
    mapping(address => uint256) public nonces;

    event UserRegistered(bytes32 indexed userIdHash, address indexed wallet);

    modifier onlyOwner() {
        require(msg.sender == owner, "Unauthorized: Only owner can pay gas");
        _;
    }

    constructor() {
        owner = msg.sender;
    }

    function registerUser(address _user, bytes32 _userIdHash, bytes memory _signature) public onlyOwner nonReentrant {
        require(_user != address(0), "Zero address");
        require(_userIdHash != bytes32(0), "Zero userIdHash");

        bytes32 messageHash = keccak256(abi.encodePacked(_userIdHash, address(this), nonces[_user]));
        bytes32 ethSignedHash = messageHash.toEthSignedMessageHash();

        address signer = ethSignedHash.recover(_signature);

        require(signer == _user, "Signature mismatch");
        require(userWallets[_userIdHash] == address(0), "UserID registered");

        userWallets[_userIdHash] = signer;
        nonces[_user]++;

        emit UserRegistered(_userIdHash, signer);
    }

    function getWallet(bytes32 _userIdHash) public view returns (address) {
        return userWallets[_userIdHash];
    }

    function withdraw() public onlyOwner nonReentrant {
        uint256 amount = address(this).balance;
        (bool success, ) = payable(owner).call{value: amount}("");
        require(success, "Withdrawal failed");
    }
}