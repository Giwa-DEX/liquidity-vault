#!/bin/bash

# Source environment variables
source .env

# Function to print usage information
print_usage() {
    echo "Usage: $0 <contractName>"
    echo ""
    echo "Available contract names:"
    echo "  - LiquidityVault"
    echo "  - SimpleOracleStrategy"
    echo "  - Operator"
    echo ""
    echo "Example: $0 SimpleOracleStrategy"
}

# Check if contract name is provided
if [ $# -eq 0 ]; then
    echo "Error: Contract name is required"
    print_usage
    exit 1
fi

# Get contract name from first argument
contractName=$1

# Validate contract name (optional - add more if needed)
case $contractName in
    "LiquidityVault"|"SimpleOracleStrategy"|"Operator")
        echo "Upgrading $contractName..."
        ;;
    *)
        echo "Warning: Unknown contract name '$contractName'"
        echo "Continuing anyway..."
        ;;
esac

# Build and execute forge script command
echo "Executing upgrade for $contractName..."
forge script ./script/Upgrade.s.sol:UpgradeScript --sig "upgrade${contractName}()" --rpc-url ${GIWA_SEPOLIA_RPC_URL} --private-key ${DEV_PRIVATE_KEY} --broadcast

# Check exit status
if [ $? -eq 0 ]; then
    echo "Upgrade completed successfully!"
else
    echo "Upgrade failed!"
    exit 1
fi
