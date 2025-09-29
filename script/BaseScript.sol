// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {Script, console} from "forge-std/Script.sol";

abstract contract BaseScript is Script {
    uint256 constant CHAIN_ID_GIWA_SEPOLIA = 91342;

    uint256 chainId;
    address owner;
    address router;
    address bookManager;

    modifier broadcast() {
        vm.startBroadcast();
        if (owner == address(0)) {
            owner = msg.sender;
        }
        _;
        vm.stopBroadcast();
    }

    function setUp() public virtual {
        chainId = block.chainid;
        if (chainId == CHAIN_ID_GIWA_SEPOLIA) {
            bookManager = 0x16CF06ECB016e449c57b94B8368f2d45D5cf343D;
            router = 0x2EF0F04fbA5bCa42cC9569f4f2E3A4D11f182600; // Controller
        } else {
            revert("Unsupported chain");
        }
    }
}
