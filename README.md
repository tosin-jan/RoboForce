# RoboForce

A SIP-010 compliant fungible token representing exposure to the automation sector, including industrial robotics, warehouse technology, and AI-driven manufacturing systems on the Stacks blockchain.

## Overview

RoboForce (ROBO) is a specialized automation exposure token that automatically tracks user holdings across three key automation sectors. The token provides transparent sector allocation tracking and performance monitoring capabilities, making it ideal for investors seeking diversified exposure to the automation industry.

## Features

- **SIP-010 Compliance**: Fully compliant with the Stacks fungible token standard
- **Sector Exposure Tracking**: Automatic allocation tracking across three automation sectors
- **Performance Monitoring**: Track sector-specific performance metrics
- **Pausable Contract**: Emergency pause functionality for enhanced security
- **Authorized Minter System**: Controlled token issuance through authorized minters
- **Transfer History**: Built-in transfer counting for auditing purposes
- **Burn Mechanism**: Token holders can burn their tokens to reduce supply

## Technical Specifications

- **Token Name**: RoboForce
- **Token Symbol**: ROBO
- **Decimals**: 6
- **Initial Supply**: 1,000,000,000 ROBO (1 billion tokens)
- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 2
- **Epoch**: 2.5

### Sector Allocation

Token holdings are automatically tracked across three automation sectors:

| Sector | Allocation | Description |
|--------|-----------|-------------|
| Industrial Robotics | 40% | Manufacturing robots, assembly automation, industrial arms |
| Warehouse Technology | 35% | Logistics automation, inventory systems, robotic fulfillment |
| AI Manufacturing | 25% | Smart factories, predictive maintenance, AI-driven production |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v1.0.0 or higher
- [Node.js](https://nodejs.org/) v16 or higher (for testing)
- [Stacks Wallet](https://www.hiro.so/wallet) (for deployment)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd RoboForce
```

2. Navigate to the contract directory:
```bash
cd RoboForce_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Reading Token Information

```clarity
;; Get token name
(contract-call? .RoboForce get-name)
;; Returns: (ok "RoboForce")

;; Get token symbol
(contract-call? .RoboForce get-symbol)
;; Returns: (ok "ROBO")

;; Get decimals
(contract-call? .RoboForce get-decimals)
;; Returns: (ok u6)

;; Check balance
(contract-call? .RoboForce get-balance 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
;; Returns: (ok u1000000)
```

### Transferring Tokens

```clarity
;; Transfer 100 ROBO tokens
(contract-call? .RoboForce transfer
  u100000000  ;; 100 tokens (with 6 decimals)
  tx-sender
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
  none)
```

### Checking Sector Exposure

```clarity
;; Get all sector exposures for a user
(contract-call? .RoboForce get-all-sector-exposures 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)

;; Get specific sector exposure
(contract-call? .RoboForce get-sector-exposure
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
  "industrial-robotics")
```

### Burning Tokens

```clarity
;; Burn 50 ROBO tokens
(contract-call? .RoboForce burn u50000000)
```

## Contract Functions Documentation

### SIP-010 Standard Functions

#### transfer
```clarity
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34)))))
```
Transfers tokens from sender to recipient. Updates sector exposures and transfer counts.

**Parameters:**
- `amount`: Number of tokens to transfer (with decimals)
- `sender`: Token sender address (must be tx-sender)
- `recipient`: Token recipient address
- `memo`: Optional transfer memo (max 34 bytes)

**Returns:** `(response bool uint)`

#### get-name
```clarity
(define-read-only (get-name))
```
Returns the token name.

**Returns:** `(response (string-ascii 9) uint)`

#### get-symbol
```clarity
(define-read-only (get-symbol))
```
Returns the token symbol.

**Returns:** `(response (string-ascii 4) uint)`

#### get-decimals
```clarity
(define-read-only (get-decimals))
```
Returns the number of decimals.

**Returns:** `(response uint uint)`

#### get-balance
```clarity
(define-read-only (get-balance (who principal)))
```
Returns the token balance for a given address.

**Parameters:**
- `who`: Address to check balance for

**Returns:** `(response uint uint)`

#### get-total-supply
```clarity
(define-read-only (get-total-supply))
```
Returns the total token supply.

**Returns:** `(response uint uint)`

#### get-token-uri
```clarity
(define-read-only (get-token-uri))
```
Returns the token metadata URI.

**Returns:** `(response (optional uint) uint)`

### Administrative Functions

#### mint-initial-supply
```clarity
(define-public (mint-initial-supply))
```
Mints the initial token supply. Can only be called once by the contract owner.

**Returns:** `(response bool uint)`

**Access:** Contract owner only

#### mint
```clarity
(define-public (mint (amount uint) (recipient principal)))
```
Mints new tokens to a specified recipient. Updates sector exposures.

**Parameters:**
- `amount`: Number of tokens to mint
- `recipient`: Address to receive minted tokens

**Returns:** `(response bool uint)`

**Access:** Contract owner or authorized minters

#### burn
```clarity
(define-public (burn (amount uint)))
```
Burns tokens from the caller's balance. Updates sector exposures.

**Parameters:**
- `amount`: Number of tokens to burn

**Returns:** `(response bool uint)`

**Access:** Any token holder

#### add-authorized-minter
```clarity
(define-public (add-authorized-minter (minter principal)))
```
Authorizes an address to mint new tokens.

**Parameters:**
- `minter`: Address to authorize

**Returns:** `(response bool uint)`

**Access:** Contract owner only

#### remove-authorized-minter
```clarity
(define-public (remove-authorized-minter (minter principal)))
```
Removes minting authorization from an address.

**Parameters:**
- `minter`: Address to deauthorize

**Returns:** `(response bool uint)`

**Access:** Contract owner only

#### pause-contract
```clarity
(define-public (pause-contract))
```
Pauses all token transfers.

**Returns:** `(response bool uint)`

**Access:** Contract owner only

#### unpause-contract
```clarity
(define-public (unpause-contract))
```
Resumes token transfers.

**Returns:** `(response bool uint)`

**Access:** Contract owner only

#### update-sector-performance
```clarity
(define-public (update-sector-performance (sector (string-ascii 32)) (performance int)))
```
Updates the performance metric for a specific sector.

**Parameters:**
- `sector`: Sector name ("industrial-robotics", "warehouse-tech", or "ai-manufacturing")
- `performance`: Performance value in basis points

**Returns:** `(response bool uint)`

**Access:** Contract owner only

### Read-Only Functions

#### get-sector-exposure
```clarity
(define-read-only (get-sector-exposure (user principal) (sector (string-ascii 32))))
```
Returns sector exposure details for a specific user and sector.

**Parameters:**
- `user`: User address
- `sector`: Sector name

**Returns:** `(response (optional {amount: uint, last-updated: uint}) uint)`

#### get-all-sector-exposures
```clarity
(define-read-only (get-all-sector-exposures (user principal)))
```
Returns all sector exposures for a user.

**Parameters:**
- `user`: User address

**Returns:** Response containing exposure data for all three sectors

#### get-sector-performance
```clarity
(define-read-only (get-sector-performance (sector (string-ascii 32))))
```
Returns performance data for a specific sector.

**Parameters:**
- `sector`: Sector name

**Returns:** `(response (optional {performance: int, last-updated: uint}) uint)`

#### get-all-sector-performance
```clarity
(define-read-only (get-all-sector-performance))
```
Returns performance data for all sectors.

**Returns:** Response containing performance data for all three sectors

#### is-authorized-minter
```clarity
(define-read-only (is-authorized-minter (minter principal)))
```
Checks if an address is an authorized minter.

**Parameters:**
- `minter`: Address to check

**Returns:** `(response bool uint)`

#### get-transfer-count
```clarity
(define-read-only (get-transfer-count (user principal)))
```
Returns the number of transfers made by a user.

**Parameters:**
- `user`: User address

**Returns:** `(response uint uint)`

#### is-paused
```clarity
(define-read-only (is-paused))
```
Returns whether the contract is currently paused.

**Returns:** `(response bool uint)`

#### get-contract-owner
```clarity
(define-read-only (get-contract-owner))
```
Returns the contract owner address.

**Returns:** `(response principal uint)`

## Deployment Guide

### Development Network (Devnet)

1. Start local Clarinet console:
```bash
clarinet integrate
```

2. Deploy and initialize contract:
```clarity
(contract-call? .RoboForce mint-initial-supply)
```

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

3. Initialize the contract:
```bash
stx call <contract-address> mint-initial-supply --testnet
```

### Mainnet Deployment

1. Review and update mainnet settings in `settings/Mainnet.toml`

2. Generate deployment plan:
```bash
clarinet deployments generate --mainnet
```

3. Review the deployment plan carefully

4. Deploy to mainnet:
```bash
clarinet deployments apply --mainnet
```

5. Initialize the contract:
```bash
stx call <contract-address> mint-initial-supply --mainnet
```

6. Verify deployment:
```bash
stx call <contract-address> get-total-supply --mainnet
```

## Security Notes

### Access Control

- **Contract Owner**: The deployer address has exclusive rights to:
  - Mint initial supply
  - Add/remove authorized minters
  - Pause/unpause the contract
  - Update sector performance metrics

- **Authorized Minters**: Addresses explicitly authorized by the owner can mint new tokens

- **Token Holders**: Any user can burn their own tokens

### Safety Features

1. **One-Time Initial Mint**: The initial supply can only be minted once, preventing accidental re-minting

2. **Pause Mechanism**: Contract owner can pause all transfers in case of emergency

3. **Transfer Validation**:
   - Prevents transfers when contract is paused
   - Ensures sender is the transaction sender
   - Validates positive transfer amounts

4. **Balance Checks**: Burn function validates sufficient balance before execution

5. **Overflow Protection**: Clarity's built-in type safety prevents integer overflow

### Best Practices

- **Key Management**: Store contract owner private keys in secure hardware wallets
- **Multi-Sig Consideration**: Consider using a multi-signature wallet as contract owner
- **Gradual Rollout**: Test thoroughly on testnet before mainnet deployment
- **Authorization Review**: Regularly audit authorized minters list
- **Performance Updates**: Update sector performance metrics from trusted oracle sources
- **Monitoring**: Monitor transfer activity and sector exposure distributions

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Action restricted to contract owner |
| u101 | err-not-token-owner | Sender is not the token owner |
| u102 | err-insufficient-balance | Insufficient token balance |
| u103 | err-invalid-amount | Invalid amount (zero or negative) |
| u104 | err-unauthorized | Unauthorized action |
| u105 | err-already-exists | Resource already exists |
| u106 | err-not-found | Resource not found |

## License

This project is provided as-is for use on the Stacks blockchain.

## Contributing

Contributions are welcome. Please ensure all tests pass before submitting pull requests.

## Support

For issues and questions, please open an issue in the repository issue tracker.
