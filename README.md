# Decentralized Interior Design Platform

A blockchain-based platform that revolutionizes the interior design industry by connecting clients directly with interior designers through a transparent, decentralized ecosystem.

## Overview

The Decentralized Interior Design Platform leverages blockchain technology to create a trustless marketplace where clients can discover, engage, and collaborate with interior designers. The platform features design proposals, 3D visualization capabilities, furniture sourcing, and comprehensive project management tools for home design projects.

## Key Features

### Designer Registry
- **Professional Portfolio Management**: Designers can showcase their work, credentials, and specialties
- **Credential Verification**: Transparent tracking of designer qualifications and certifications
- **Rating System**: Community-driven ratings based on completed projects and client satisfaction
- **Availability Management**: Real-time tracking of designer availability and project capacity
- **Project History**: Comprehensive record of completed projects and client testimonials

### Client Benefits
- Direct access to verified interior designers
- Transparent pricing and project proposals
- Immutable record of design agreements
- Trustless payment and milestone tracking
- Access to designer ratings and past work

### Designer Benefits
- Decentralized portfolio hosting
- Direct client relationships without intermediaries
- Transparent reputation building
- Automated payment processing
- Project management tools

## Smart Contracts

### Designer Registry Contract
The core smart contract manages:
- Designer registration and profile management
- Portfolio and credential storage
- Rating and review system
- Availability scheduling
- Project completion tracking
- Designer verification status

## Technology Stack

- **Blockchain**: Stacks blockchain
- **Smart Contracts**: Clarity language
- **Development Framework**: Clarinet

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for interaction
- Node.js and npm (for testing)

### Installation

```bash
# Clone the repository
git clone https://github.com/LishaAngevine/decentralized-interior-design.git

# Navigate to project directory
cd decentralized-interior-design

# Install dependencies
npm install

# Run contract checks
clarinet check
```

### Testing

```bash
# Run all tests
npm test

# Run specific test suite
clarinet test tests/designer-registry_test.ts
```

## Usage

### For Designers

1. **Register**: Create your designer profile with credentials and specialties
2. **Build Portfolio**: Add your past projects and design work
3. **Set Availability**: Manage your calendar and project capacity
4. **Receive Proposals**: Get client requests and submit design proposals
5. **Deliver Work**: Complete projects and receive automated payments

### For Clients

1. **Browse Designers**: Search for designers by specialty, rating, and availability
2. **Review Portfolios**: Examine past work and client testimonials
3. **Request Proposals**: Submit project details and receive design proposals
4. **Track Progress**: Monitor project milestones and deliverables
5. **Rate Experience**: Provide feedback to build designer reputation

## Contract Architecture

The platform uses a modular smart contract architecture:

- **Designer Registry**: Core contract for designer management
- **Data Structures**: Efficient storage of designer profiles, ratings, and projects
- **Access Control**: Role-based permissions for different operations
- **Event Logging**: Transparent tracking of all platform activities

## Security

- All smart contracts are written in Clarity for maximum security
- No cross-contract calls to minimize attack surface
- Comprehensive input validation
- Immutable records of designer credentials and ratings
- Transparent and auditable operations

## Roadmap

- [ ] Phase 1: Designer registry and profile management
- [ ] Phase 2: Project proposal system
- [ ] Phase 3: 3D visualization integration
- [ ] Phase 4: Furniture sourcing marketplace
- [ ] Phase 5: Payment and escrow system
- [ ] Phase 6: Client review and rating expansion

## Contributing

Contributions are welcome! Please read our contributing guidelines before submitting pull requests.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Contact

For questions or support, please open an issue in the GitHub repository.

## Acknowledgments

Built on the Stacks blockchain with Clarity smart contracts, enabling secure and transparent interior design collaboration.
