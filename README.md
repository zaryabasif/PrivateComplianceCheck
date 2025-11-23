# Private Compliance Check

A privacy-preserving compliance verification system built on Zama's FHEVM (Fully Homomorphic Encryption Virtual Machine). This project enables factories to submit encrypted measurements for compliance checking without revealing actual values, ensuring complete privacy of sensitive business metrics.

## Description of the Idea

**Private Compliance Check** is a decentralized application that allows factories to verify compliance with regulatory thresholds while maintaining complete data privacy through Fully Homomorphic Encryption (FHE).

**How it works:**
1. **Admin/Regulator** sets an encrypted compliance threshold (e.g., minimum quality score, emission limit)
2. **Factory** submits encrypted measurements to the smart contract
3. **Smart Contract** performs encrypted comparison: `measurement >= threshold`
4. **Result** is returned as encrypted boolean (OK/NOK) that can only be decrypted by authorized parties

**Key Features:**
- Complete privacy: Neither measurements nor thresholds are ever revealed on-chain
- Verifiable compliance: Results are cryptographically verified
- Decentralized: No trusted third party required
- User-controlled decryption: Results can only be decrypted by the factory owner using EIP-712 signatures

## Prerequisites

- **Node.js**: Version 20 or higher
- **npm**: Version 7.0.0 or higher
- **MetaMask** or compatible Web3 wallet
- **Infura API Key** (for Sepolia deployment)
- **Sepolia ETH** (for testnet deployment)

## Sepolia Address
```
0x614083a5fBe39903015b2F1579E915473959D46d
```

## Installation

1. Clone the repository and install dependencies:

```bash
npm install
```

2. Set up environment variables:

```bash
# Set your mnemonic (12-word seed phrase)
npx hardhat vars set MNEMONIC

# Set your Infura API key for Sepolia network access
npx hardhat vars set INFURA_API_KEY

# Optional: Set Etherscan API key for contract verification
npx hardhat vars set ETHERSCAN_API_KEY
```

## Project Structure

```
private-compliance-check/
├── contracts/
│   └── PrivateComplianceCheck.sol    # Main FHE smart contract ⭐
├── deploy/
│   └── deploy.ts                      # Universal deployment script
├── frontend/
│   └── public/
│       └── index.html                 # Web UI (standalone HTML) ⭐
├── test/                              # Test files
├── tasks/                             # Custom Hardhat tasks
├── hardhat.config.ts                  # Hardhat configuration
└── package.json                       # Dependencies and scripts
```

**Main Files:**
- `contracts/PrivateComplianceCheck.sol` - Core smart contract implementing FHE-based compliance verification
- `frontend/public/index.html` - Complete web interface with Zama Relayer SDK integration

## How to Launch

### Backend (Smart Contract)

#### Clean Build Artifacts

Before compilation, clean previous build artifacts:

```bash
npx hardhat clean
rm -rf deployments
rm -rf artifacts cache
```

#### Compile the Contract

```bash
npx hardhat compile
```

This compiles `contracts/PrivateComplianceCheck.sol` and generates TypeScript types.

#### Run Tests Locally

```bash
npm run test
```

#### Deploy to Sepolia Testnet

```bash
npx hardhat deploy --network sepolia
```

The deployment script will automatically:
- Detect the `PrivateComplianceCheck.sol` contract
- Deploy it using the configured deployer account
- Display the deployed contract address
- Store deployment info in `deployments/sepolia/` directory

#### Verify Contract on Etherscan (Sepolia)

```bash
npm run verify:sepolia -- <CONTRACT_ADDRESS>
```

### Frontend (Web UI)

The frontend is a standalone HTML file that can be served locally or hosted on any static hosting service.

#### Serve Locally with Python

```bash
cd frontend/public
python3 -m http.server 8080
```

Then open `http://localhost:8080` in your browser.

## How to Deploy the Contract

### Step-by-Step Deployment

1. **Clean previous builds:**
```bash
npx hardhat clean
rm -rf deployments
rm -rf artifacts cache
```

2. **Compile the contract:**
```bash
npx hardhat compile
```

3. **Deploy to Sepolia:**
```bash
npx hardhat deploy --network sepolia
```

4. **Note the deployed contract address** from the output:
```
Deployed at: 0x614083a5fBe39903015b2F1579E915473959D46d
```

5. **Update the frontend:** Edit `frontend/public/index.html` line 507 with your new contract address

6. **Verify on Etherscan (optional but recommended):**
```bash
npx hardhat verify --network sepolia <CONTRACT_ADDRESS>
```

### Custom Deployment with Environment Variables

You can customize the deployment using environment variables:

```bash
# Deploy specific contract
CONTRACT_NAME=PrivateComplianceCheck npm run deploy:sepolia

# Deploy with custom confirmations
WAIT_CONFIRMS=3 npm run deploy:sepolia

# Deploy with constructor arguments (if needed)
CONSTRUCTOR_ARGS='["0xOwnerAddress"]' npm run deploy:sepolia
```

## Example Commands

### Setting Encrypted Threshold (Owner Only)

**Via Web UI:**
1. Navigate to the "Admin — Threshold" tab
2. Enter threshold value (e.g., 100)
3. Click "Encrypt threshold"
4. Click "Send setEncryptedThreshold()"

**Via Hardhat Console:**
```javascript
// Connect to deployed contract
const contract = await ethers.getContractAt(
  "PrivateComplianceCheck",
  "0x614083a5fBe39903015b2F1579E915473959D46d"
);

// For testing: set plaintext threshold
await contract.setThresholdPlain(100);

// Check if threshold is set
const isSet = await contract.isThresholdSet();
console.log("Threshold set:", isSet);
```

### Submitting Encrypted Measurement (Factory)

**Via Web UI:**
1. Navigate to the "Factory — Check" tab
2. Enter measurement value (e.g., 125)
3. Click "Encrypt"
4. Click "Send verifyCompliance()"
5. Click "User Decrypt (EIP-712)" to see result


### Running Tests on Sepolia

```bash
npm run test:sepolia
```

## Quick Command Reference

**Full deployment workflow:**
```bash
# 1. Clean everything
npx hardhat clean
rm -rf deployments
rm -rf artifacts cache

# 2. Compile
npx hardhat compile

# 3. Deploy to Sepolia
npx hardhat deploy --network sepolia
```

## Available Scripts

| Script                  | Description                              |
|------------------------|------------------------------------------|
| `npm run compile`      | Compile smart contracts                  |
| `npm run test`         | Run local tests (FHEVM mock)            |
| `npm run test:sepolia` | Run tests on Sepolia testnet            |
| `npm run deploy:localhost` | Deploy to local Hardhat node       |
| `npm run lint`         | Run linting (Solidity + TypeScript)     |
| `npm run clean`        | Clean build artifacts                   |
| `npm run coverage`     | Generate test coverage report           |
| `npx hardhat deploy --network sepolia` | Direct deployment to Sepolia |
| `npx hardhat verify --network sepolia <ADDRESS>` | Verify on Etherscan |

## Contract Address

**Sepolia Testnet:**
```
0x1d0955fDEd290FAaf7e14E09BF3296769E3a1839
```

View on Etherscan: https://sepolia.etherscan.io/address/0x1d0955fDEd290FAaf7e14E09BF3296769E3a1839

**Network Details:**
- Network: Sepolia Testnet
- Chain ID: 11155111
- RPC URL: https://sepolia.infura.io/v3/YOUR_API_KEY

## Contract Functions

### Owner Functions

- `setEncryptedThreshold(externalEuint32, bytes)` - Set encrypted compliance threshold
- `setThresholdPlain(uint32)` - Set threshold as plaintext (testing only)
- `publishResult(address)` - Make a factory's result publicly decryptable
- `grantResultAccess(address, address)` - Grant result access to specific address

### Factory Functions

- `verifyCompliance(externalEuint32, bytes)` - Submit encrypted measurement for verification
- `getComplianceResult()` - Get encrypted result handle

### View Functions

- `isThresholdSet()` - Check if threshold has been set
- `getThresholdHandle()` - Get threshold handle (owner only)
- `owner()` - Get contract owner address

## UI Screenshots

The web interface provides two main views:

1. **Factory View** - Submit encrypted measurements and decrypt results
   - Encrypt measurement locally using Zama Relayer SDK
   - Submit verification transaction
   - User-controlled decryption via EIP-712 signature
<img width="1920" height="912" alt="image" src="https://github.com/user-attachments/assets/0506a233-14d6-451e-83ff-9b6a32d0dc6a" />


2. **Admin View** - Set encrypted compliance threshold
   - Owner-only interface
   - Encrypt and set threshold value
   - Threshold remains encrypted on-chain
<img width="1920" height="912" alt="image" src="https://github.com/user-attachments/assets/854066da-53cd-4a7a-bd9f-2488139b5396" />


**Key UI Features:**
- Real-time transaction monitoring
- Encrypted handle and proof display
- Session management (clear/copy handles)
- Direct Etherscan integration
- Network and wallet status indicators

## Security Considerations

- **Threshold Security:** The threshold is encrypted and can only be set once by the owner
- **Result Privacy:** Compliance results are encrypted and require EIP-712 signature to decrypt
- **Owner Privileges:** Only the owner can set threshold and grant result access
- **Testing Function:** `setThresholdPlain()` should be removed in production deployments

## Technology Stack

- **Smart Contracts:** Solidity 0.8.24+
- **FHE Framework:** Zama FHEVM
- **Development:** Hardhat, TypeScript
- **Frontend:** Vanilla JavaScript with ethers.js v6
- **Encryption:** Zama Relayer SDK
- **Network:** Ethereum Sepolia Testnet

## Resources

- **FHEVM Documentation:** https://docs.zama.ai/fhevm
- **Zama Relayer SDK:** https://docs.zama.ai/protocol/solidity-guides/development-guide/relayer-sdk
- **Hardhat Guide:** https://hardhat.org/getting-started/
- **Sepolia Faucet:** https://sepoliafaucet.com/

## License

This project is licensed under the BSD-3-Clause-Clear License. See the [LICENSE](LICENSE) file for details.

## Support

- **GitHub Issues:** Report bugs or request features
- **FHEVM Docs:** https://docs.zama.ai
- **Zama Discord:** https://discord.gg/zama

---

**Built with Zama FHEVM - Privacy-Preserving Smart Contracts**
