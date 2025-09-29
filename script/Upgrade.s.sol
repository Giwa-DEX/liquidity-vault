// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

import {BaseScript} from "./BaseScript.sol";
import {console} from "forge-std/console.sol";
import {stdJson} from "forge-std/StdJson.sol";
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

contract UpgradeScript is BaseScript {
    struct DeploymentAddresses {
        address liquidityVaultImpl;
        address liquidityVault;
        address chainlinkOracle;
        address simpleOracleStrategyImpl;
        address simpleOracleStrategy;
        address operatorImpl;
        address operator;
        address minter;
    }

    DeploymentAddresses public deployment;

    function loadDeploymentAddresses() public view returns (DeploymentAddresses memory) {
        string memory deploymentFile = string(abi.encodePacked("deployments/", vm.toString(chainId), ".json"));
        string memory jsonData = vm.readFile(deploymentFile);

        return DeploymentAddresses({
            liquidityVaultImpl: stdJson.readAddress(jsonData, "$.LiquidityVault_Implementation"),
            liquidityVault: stdJson.readAddress(jsonData, "$.LiquidityVault"),
            chainlinkOracle: stdJson.readAddress(jsonData, "$.ChainlinkOracle"),
            simpleOracleStrategyImpl: stdJson.readAddress(jsonData, "$.SimpleOracleStrategy_Implementation"),
            simpleOracleStrategy: stdJson.readAddress(jsonData, "$.SimpleOracleStrategy"),
            operatorImpl: stdJson.readAddress(jsonData, "$.Operator_Implementation"),
            operator: stdJson.readAddress(jsonData, "$.Operator"),
            minter: stdJson.readAddress(jsonData, "$.Minter")
        });
    }

    function setUp() public override {
        super.setUp();

        // Load deployment addresses
        deployment = loadDeploymentAddresses();

        // Log loaded addresses
        console.log("Loaded Deployment Addresses:");
        console.log("LiquidityVault_Implementation:", deployment.liquidityVaultImpl);
        console.log("LiquidityVault:", deployment.liquidityVault);
        console.log("ChainlinkOracle:", deployment.chainlinkOracle);
        console.log("SimpleOracleStrategy_Implementation:", deployment.simpleOracleStrategyImpl);
        console.log("SimpleOracleStrategy:", deployment.simpleOracleStrategy);
        console.log("Operator_Implementation:", deployment.operatorImpl);

        console.log("Operator:", deployment.operator);
        console.log("Minter:", deployment.minter);
    }

    function upgradeSimpleOracleStrategy() public broadcast {
        // Deploy new implementation
        address newImplementation = address(
            new SimpleOracleStrategy(
                IOracle(deployment.chainlinkOracle),
                ILiquidityVault(deployment.liquidityVault),
                IBookManager(bookManager)
            )
        );

        // Upgrade the proxy to point to new implementation
        SimpleOracleStrategy proxy = SimpleOracleStrategy(deployment.simpleOracleStrategy);
        proxy.upgradeToAndCall(newImplementation, "");

        console.log("SimpleOracleStrategy upgraded to:", newImplementation);
    }
}
