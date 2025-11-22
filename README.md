# FreeEntry Wallet Smart Contract

## Overview

FreeEntry Wallet is a Clarity smart contract built on the Stacks blockchain that solves the "chicken-and-egg problem" of cryptocurrency adoption. New users can create wallets and receive their first tokens without needing STX for gas fees, removing the barrier of needing crypto to use crypto.

## Problem Statement

Traditional blockchain onboarding requires users to:
1. Acquire cryptocurrency (usually through exchanges)
2. Pay gas fees to interact with the blockchain
3. This creates a frustrating barrier for newcomers

**FreeEntry Wallet eliminates this friction** by allowing sponsors to cover gas fees for new users while automatically distributing welcome tokens.

## Features

- ✅ **Gas-Free Wallet Creation**: New users can create wallets without owning STX
- ✅ **Automatic Welcome Bonus**: First-time users receive 1000 tokens upon wallet creation
- ✅ **Sponsored Transactions**: Whitelisted sponsors can pay gas fees for users
- ✅ **Built-in Token System**: Native fungible token for immediate use
- ✅ **One-Time Claiming**: Prevents abuse by allowing only one claim per user
- ✅ **Admin Controls**: Flexible management of sponsors and bonus amounts

## Smart Contract Details

### Token Information

- **Token Name**: free-entry-token
- **Default Welcome Bonus**: 1,000,000,000 units (1000 tokens with 6 decimals)
- **Initial Supply**: 10,000,000,000,000 units (10 million tokens)

### Constants

```clarity
welcome-bonus: u1000000000 (1000 tokens)
```

### Error Codes

- `u100`: Owner-only function
- `u101`: Bonus already claimed
- `u102`: Insufficient balance
- `u103`: Transfer failed
- `u104`: Invalid amount

## Installation & Deployment

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet for deployment
- STX for deployment gas fees

### Deployment Steps

1. **Clone or create project**:
```bash
clarinet new freeentry-wallet
cd freeentry-wallet
```

2. **Add the contract**:
   - Save the contract code as `contracts/freeentry-wallet.clar`

3. **Test locally**:
```bash
clarinet console
```

4. **Deploy to testnet**:
```bash
clarinet deploy --testnet
```

5. **Deploy to mainnet**:
```bash
clarinet deploy --mainnet
```

## Usage Guide

### For New Users

#### Creating Your First Wallet

```clarity
;; Call this function to create wallet and receive welcome tokens
(contract-call? .freeentry-wallet create-wallet-and-claim)
```

**Result**: You'll receive 1000 free-entry-tokens automatically!

#### Checking Your Balance

```clarity
(contract-call? .freeentry-wallet get-balance 'YOUR-PRINCIPAL-ADDRESS)
```

#### Transferring Tokens

```clarity
(contract-call? .freeentry-wallet transfer u1000000 tx-sender 'RECIPIENT-ADDRESS)
```

### For Sponsors

Sponsors are whitelisted addresses that can pay gas fees for new users.

#### Sponsoring a Transfer

```clarity
(contract-call? .freeentry-wallet sponsor-transfer u1000000 'RECIPIENT-ADDRESS)
```

### For Contract Owner/Admin

#### Add a Sponsor

```clarity
(contract-call? .freeentry-wallet add-sponsor 'SPONSOR-PRINCIPAL)
```

#### Remove a Sponsor

```clarity
(contract-call? .freeentry-wallet remove-sponsor 'SPONSOR-PRINCIPAL)
```

#### Update Welcome Bonus Amount

```clarity
;; Set to 2000 tokens (with 6 decimals)
(contract-call? .freeentry-wallet set-welcome-amount u2000000000)
```

#### Mint More Tokens

```clarity
;; Mint 1 million tokens to an address
(contract-call? .freeentry-wallet mint u1000000000000 'RECIPIENT-ADDRESS)
```

## Read-Only Functions

### Check if User Has Wallet

```clarity
(contract-call? .freeentry-wallet has-wallet 'USER-PRINCIPAL)
```

### Check if User Claimed Bonus

```clarity
(contract-call? .freeentry-wallet has-claimed-bonus 'USER-PRINCIPAL)
```

### Check if Address is Sponsor

```clarity
(contract-call? .freeentry-wallet is-sponsor 'ADDRESS-PRINCIPAL)
```

### Get Total Supply

```clarity
(contract-call? .freeentry-wallet get-total-supply)
```

### Get Welcome Amount

```clarity
(contract-call? .freeentry-wallet get-welcome-amount)
```

## Architecture

### Data Structures

1. **user-wallets**: Maps principal addresses to wallet creation status
2. **claimed-bonus**: Tracks which users have claimed their welcome bonus
3. **sponsor-whitelist**: Manages authorized sponsors
4. **free-entry-token**: Fungible token implementation

### Security Features

- ✅ One wallet per address
- ✅ One bonus claim per user
- ✅ Owner-only admin functions
- ✅ Whitelisted sponsor system
- ✅ Amount validation on all transfers
- ✅ No reentrancy vulnerabilities

## Use Cases

1. **DApp Onboarding**: Help users start using your dApp immediately
2. **Community Growth**: Distribute tokens to new community members
3. **Educational Platforms**: Give students tokens to learn blockchain
4. **Gaming**: Provide initial game tokens without friction
5. **DAOs**: Onboard new members with governance tokens

## Integration Example

### JavaScript/TypeScript Integration

```typescript
import { callReadOnlyFunction, makeContractCall } from '@stacks/transactions';

// Create wallet and claim bonus
async function createWallet(userAddress: string) {
  const txOptions = {
    contractAddress: 'CONTRACT-ADDRESS',
    contractName: 'freeentry-wallet',
    functionName: 'create-wallet-and-claim',
    functionArgs: [],
    senderAddress: userAddress,
    network: 'testnet', // or 'mainnet'
  };
  
  return await makeContractCall(txOptions);
}

// Check balance
async function getBalance(address: string) {
  const options = {
    contractAddress: 'CONTRACT-ADDRESS',
    contractName: 'freeentry-wallet',
    functionName: 'get-balance',
    functionArgs: [principalCV(address)],
    network: 'testnet',
    senderAddress: address,
  };
  
  return await callReadOnlyFunction(options);
}
```

## Best Practices

1. **Monitor Supply**: Regularly check token supply and mint more as needed
2. **Vet Sponsors**: Only add trusted addresses to sponsor whitelist
3. **Adjust Welcome Bonus**: Update based on token value and user needs
4. **Transaction Batching**: Sponsors should batch operations for efficiency
5. **User Education**: Teach users about wallet security and private keys

## Roadmap

- [ ] Multi-token support
- [ ] Tiered welcome bonuses
- [ ] Referral system
- [ ] Time-locked rewards
- [ ] Cross-chain bridge integration

## Testing

### Unit Tests (Clarinet)

```clarity
;; Test wallet creation
(contract-call? .freeentry-wallet create-wallet-and-claim)
;; Expected: (ok true)

;; Test duplicate claim prevention
(contract-call? .freeentry-wallet create-wallet-and-claim)
;; Expected: (err u101)

;; Test balance after claim
(contract-call? .freeentry-wallet get-balance tx-sender)
;; Expected: (ok u1000000000)
```

## FAQ

**Q: Can I claim the welcome bonus multiple times?**  
A: No, each address can only claim once to prevent abuse.

**Q: What happens if the contract runs out of tokens?**  
A: The owner can mint more tokens using the `mint` function.

**Q: How do sponsored transactions work?**  
A: Stacks supports sponsored transactions where one party pays gas fees while another initiates the transaction.

**Q: Can I change the welcome bonus amount?**  
A: Yes, the contract owner can update it using `set-welcome-amount`.

**Q: Is this contract audited?**  
A: This is a reference implementation. Please conduct a professional audit before mainnet deployment.

## Security Considerations

- Always verify contract deployment address
- Keep admin private keys secure
- Monitor sponsor activity
- Set appropriate welcome bonus amounts
- Consider rate limiting for production use

## Contributing

Contributions are welcome! Please submit issues and pull requests.

## License

MIT License - Feel free to use and modify for your projects.

## Support

For questions and support:
- Open an issue on GitHub
- Join the Stacks community forum
- Check Clarity documentation at [docs.stacks.co](https://docs.stacks.co)
