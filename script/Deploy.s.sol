// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {console} from "forge-std/console.sol";

import {BaseScript} from "./BaseScript.sol";
import {ERC1967Proxy} from "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";
import {IBookManager} from "core/interfaces/IBookManager.sol";

import {LiquidityVault} from "../src/LiquidityVault.sol";
import {ILiquidityVault} from "../src/interfaces/ILiquidityVault.sol";
import {IOracle} from "../src/interfaces/IOracle.sol";
import {IDatastreamOracle} from "../src/interfaces/IDatastreamOracle.sol";
import {ChainlinkOracle} from "../src/oracle/ChainlinkOracle.sol";
import {SimpleOracleStrategy} from "../src/SimpleOracleStrategy.sol";
import {Operator} from "../src/Operator.sol";
import {Minter} from "../src/Minter.sol";

contract DeployScript is BaseScript {
    address payable liquidityVault;
    address oracle;
    address strategy;
    address operator;
    address minter;

    function run() public broadcast {
        address liquidityVaultTemplate = address(new LiquidityVault(IBookManager(bookManager), 100));
        liquidityVault = payable(
            address(
                new ERC1967Proxy(
                    liquidityVaultTemplate, abi.encodeWithSelector(LiquidityVault.initialize.selector, owner)
                )
            )
        );
        LiquidityVault(liquidityVault).initializeMetadata("Giwa DEX Liquidity Vault", "GLV", "ETH");

        oracle = _deployOracle();
        strategy = _deployStrategy();
        operator = _deployOperator();
        minter = _deployMinter();

        console.log("LiquidityVault deployed to: ", address(liquidityVault));
        console.log("Oracle deployed to: ", address(oracle));
        console.log("Strategy deployed to: ", address(strategy));
        console.log("Operator deployed to: ", address(operator));
        console.log("Minter deployed to: ", address(minter));

        SimpleOracleStrategy(strategy).setOperator(operator, true);
    }

    function _deployOracle() internal returns (address) {
        if (chainId == CHAIN_ID_GIWA_SEPOLIA) {
            return address(new ChainlinkOracle(address(0), 1 days, 1 hours, owner));
        } else {
            revert("Unsupported chain");
        }
    }

    function _deployStrategy() internal returns (address) {
        if (chainId == CHAIN_ID_GIWA_SEPOLIA) {
            address template = address(
                new SimpleOracleStrategy(IOracle(oracle), ILiquidityVault(liquidityVault), IBookManager(bookManager))
            );
            return address(
                new ERC1967Proxy(template, abi.encodeWithSelector(SimpleOracleStrategy.initialize.selector, owner))
            );
        } else {
            revert("Unsupported chain");
        }
    }

    function _deployOperator() internal returns (address) {
        if (chainId == CHAIN_ID_GIWA_SEPOLIA) {
            address template = address(new Operator(ILiquidityVault(liquidityVault), IDatastreamOracle(address(0))));
            return address(new ERC1967Proxy(template, abi.encodeWithSelector(Operator.initialize.selector, owner, 0)));
        } else {
            revert("Unsupported chain");
        }
    }

    function _deployMinter() internal returns (address) {
        if (chainId == CHAIN_ID_GIWA_SEPOLIA) {
            return address(new Minter(bookManager, liquidityVault, router));
        } else {
            revert("Unsupported chain");
        }
    }
}
