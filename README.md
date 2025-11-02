# Crowdfunding Platform

## Overview

A decentralized crowdfunding platform built on the Stacks blockchain using Clarity smart contracts. This platform enables transparent, milestone-based crowdfunding campaigns where funds are held in escrow and released only upon completion of predefined milestones.

## Description

Decentralized crowdfunding with milestone-based fund releases and transparent fund management. Contributors can support projects with confidence knowing that funds are locked in escrow until campaign milestones are verified and achieved. If milestones are not met, contributors can receive refunds.

## Key Features

### 🎯 Milestone-Based Funding
- Campaign creators define specific milestones with funding allocations
- Funds are released incrementally as milestones are completed
- Transparent tracking of progress and fund distribution

### 🔒 Secure Escrow Management
- All contributions are locked in smart contract escrow
- Funds cannot be arbitrarily withdrawn
- Automated release mechanism upon milestone verification

### 💰 Contribution Tracking
- Individual contribution records for each backer
- Real-time campaign progress monitoring
- Contribution history and analytics

### 🔄 Refund Protection
- Automated refund mechanism if campaign fails
- Milestone-based refund conditions
- Fair dispute resolution process

### ✅ Transparent Operations
- On-chain verification of all transactions
- Public campaign information
- Immutable record of milestones and achievements

## Smart Contracts

### crowdfund-escrow-manager
Core contract handling:
- Campaign creation and configuration
- Contribution collection and management
- Escrow fund locking
- Milestone-based fund release
- Refund processing for failed campaigns

## Technology Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Clarinet SDK

## Project Structure

```
Crowdfunding-Platform/
├── contracts/
│   └── crowdfund-escrow-manager.clar
├── tests/
│   └── crowdfund-escrow-manager.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
└── README.md
```

## Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm for testing

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd Crowdfunding-Platform
```

2. Check contract syntax:
```bash
clarinet check
```

3. Run tests:
```bash
clarinet test
```

## Usage

### Creating a Campaign
Campaign creators can initialize a new crowdfunding campaign with:
- Funding goal
- Campaign duration
- Milestone definitions
- Fund allocation per milestone

### Contributing to Campaigns
Backers can:
- Browse active campaigns
- Contribute STX tokens
- Track campaign progress
- Claim refunds if applicable

### Milestone Management
Campaign creators can:
- Submit milestone completion evidence
- Request fund release upon verification
- Update campaign status

## Security Considerations

- All funds are held in contract escrow until proper conditions are met
- Milestone verification prevents premature fund release
- Time-locked mechanisms ensure fair participation
- Refund logic protects contributors from failed campaigns

## Development

### Running Local Development Environment
```bash
clarinet integrate
```

### Testing Contracts
```bash
clarinet test
```

### Checking Contract Syntax
```bash
clarinet check
```

## Contributing

Contributions are welcome! Please follow these steps:
1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## License

MIT License - see LICENSE file for details

## Support

For questions, issues, or contributions, please open an issue on the GitHub repository.

## Roadmap

- [ ] Enhanced milestone verification mechanisms
- [ ] Multi-signature milestone approval
- [ ] Campaign analytics dashboard
- [ ] Integration with decentralized storage for campaign media
- [ ] Reputation system for campaign creators
- [ ] Advanced refund policies and dispute resolution

---

Built with ❤️ on Stacks blockchain
