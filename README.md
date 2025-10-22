# Takeout Menu Collection Justification System

## Overview

The Takeout Menu Collection Justification System is a blockchain-based smart contract platform that rationalizes your drawer full of menus from places you order from once. This decentralized system helps you manage your takeout menu archaeology and predicts ordering patterns.

## Description

Rationalizes drawer full of menus for places you order from once.

## Features

### Menu Hoarding Archaeology
- **Carbon Dating Capabilities**: Systematically catalog and date menus from restaurants that may have closed
- **Historical Preservation**: Store menu metadata on-chain for posterity
- **Provenance Tracking**: Maintain verifiable records of menu collection history

### Ordering Pattern Analysis
- **Prediction Engine**: Analyze ordering behavior to predict future choices
- **Usual Order Tracking**: Record and validate your "usual" across different establishments
- **Statistical Modeling**: Calculate probability of ordering the same thing despite menu variety

## Smart Contracts

This project consists of two core smart contracts:

1. **menu-hoarding-archaeology.clar**
   - Carbon dates menus from restaurants that closed in 2019
   - Manages menu inventory and historical records
   - Provides authentication and verification mechanisms

2. **ordering-same-thing-probability.clar**
   - Predicts you'll order the usual despite menu collection
   - Tracks ordering patterns and preferences
   - Calculates statistical probabilities for repeat orders

## Technical Stack

- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Blockchain**: Stacks
- **Testing**: Vitest

## Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm
- Git

### Installation

```bash
git clone <repository-url>
cd Takeout-Menu-Collection-Justification-System
npm install
```

### Development

Check contract syntax:
```bash
clarinet check
```

Run tests:
```bash
npm test
```

### Project Structure

```
.
├── contracts/
│   ├── menu-hoarding-archaeology.clar
│   └── ordering-same-thing-probability.clar
├── tests/
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## Usage

### Menu Hoarding Archaeology

The archaeology contract allows you to:
- Register menus with timestamp and restaurant metadata
- Query historical menu data
- Verify menu authenticity
- Track restaurant closure dates

### Ordering Probability

The probability contract enables:
- Recording order history per restaurant
- Calculating "usual order" probability
- Analyzing ordering patterns over time
- Predicting future ordering behavior

## Contract Functions

### menu-hoarding-archaeology.clar
- `register-menu`: Add a new menu to the collection
- `get-menu-data`: Retrieve menu information
- `update-restaurant-status`: Mark restaurant as active/closed
- `calculate-menu-age`: Determine menu age in days

### ordering-same-thing-probability.clar
- `record-order`: Log a new order
- `get-usual-order`: Retrieve most frequent order
- `calculate-probability`: Compute likelihood of repeat order
- `get-order-history`: Fetch complete ordering history

## Testing

Run the test suite:
```bash
clarinet test
```

Run specific contract tests:
```bash
npm test -- menu-hoarding-archaeology
npm test -- ordering-same-thing-probability
```

## Deployment

### Devnet
```bash
clarinet integrate
```

### Testnet/Mainnet
Configure your deployment settings in `settings/Testnet.toml` or `settings/Mainnet.toml`, then deploy using:
```bash
clarinet deploy --testnet
# or
clarinet deploy --mainnet
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## License

MIT License

## Contact

For questions or support, please open an issue in the GitHub repository.

## Acknowledgments

- Built with Clarity smart contract language
- Powered by the Stacks blockchain
- Developed using Clarinet framework
