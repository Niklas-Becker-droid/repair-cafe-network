# Repair Cafe Network

A decentralized network of community repair cafes that help people fix items instead of throwing them away. This smart contract system enables skill sharing, tool libraries, repair tutorials, and waste reduction tracking across a distributed network of repair cafes.

## Overview

The Repair Cafe Network is built on blockchain technology to create a sustainable, community-driven approach to reducing waste through repair and refurbishment. Rather than discarding broken items, community members can connect with skilled volunteers, access tool libraries, and learn repair techniques that extend the life of their belongings.

## System Architecture

The network consists of two main smart contracts:

### 1. Repair Coordination Contract (`repair-coordination.clar`)
- **Event Management**: Coordinates repair events and schedules across participating cafes
- **Volunteer Matching**: Matches skilled volunteers with repair requests based on expertise and item types
- **Tool Libraries**: Manages shared tool inventories and equipment lending between cafes
- **Tutorial System**: Handles creation and sharing of repair tutorials for common fixes
- **Quality Assurance**: Implements safety guidelines and quality standards for repair activities

### 2. Impact Tracking Contract (`impact-tracking.clar`)
- **Waste Reduction Metrics**: Tracks environmental impact from successful repairs and item life extension
- **Community Engagement**: Monitors participation levels and educational outreach effectiveness
- **Volunteer Recognition**: Manages rewards and recognition for active repair volunteers and skill sharers
- **Advocacy Support**: Provides data for right-to-repair policy development and advocacy efforts
- **Sustainability Reporting**: Generates reports on community impact and environmental benefits

## Key Features

### 🔧 Skill Matching
- Connect repair requests with volunteers who have the right skills
- Track volunteer expertise and specializations
- Enable knowledge transfer and mentoring relationships

### 📚 Tool Library Management
- Shared inventory of repair tools and equipment
- Lending system with tracking and maintenance schedules
- Tool request and reservation system

### 🎓 Educational Resources
- Community-generated repair tutorials and guides
- Step-by-step instructions for common repairs
- Safety guidelines and best practices

### 📊 Impact Measurement
- Track items saved from landfills
- Calculate environmental impact and carbon footprint reduction
- Monitor community engagement and growth

### 🏆 Recognition System
- Reward active volunteers and skill sharers
- Track repair success rates and community contributions
- Enable reputation building within the network

## Smart Contract Features

- **Decentralized Governance**: Community-driven decision making for network policies
- **Transparent Operations**: All activities recorded on blockchain for accountability
- **Cross-Cafe Collaboration**: Enable resource sharing between different repair cafes
- **Scalable Architecture**: Support for growing network of participating locations
- **Data Privacy**: Protect user information while enabling community coordination

## Getting Started

### Prerequisites
- Clarinet development environment
- Node.js and npm/yarn for frontend development
- Basic understanding of Clarity smart contracts

### Installation

1. Clone the repository:
```bash
git clone https://github.com/Niklas-Becker-droid/repair-cafe-network.git
cd repair-cafe-network
```

2. Install dependencies:
```bash
npm install
```

3. Run contract tests:
```bash
clarinet test
```

4. Check contract syntax:
```bash
clarinet check
```

## Contract Development

The contracts are written in Clarity and follow these principles:

- **Security First**: All functions include proper access controls and validation
- **Gas Efficiency**: Optimized for minimal transaction costs
- **Extensibility**: Designed to support future feature additions
- **Community Focus**: Built around community needs and governance

## Testing

Comprehensive test suites are included for both contracts:

```bash
# Run all tests
clarinet test

# Run specific test file
clarinet test tests/repair-coordination_test.ts
clarinet test tests/impact-tracking_test.ts
```

## Deployment

The contracts can be deployed to Stacks testnet or mainnet:

```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet (production)
clarinet deploy --mainnet
```

## Contributing

We welcome contributions from the community! Please see our contributing guidelines and code of conduct.

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## Community Impact

The Repair Cafe Network aims to:

- **Reduce Waste**: Keep functional items out of landfills through community repair
- **Build Skills**: Share knowledge and teach repair techniques across generations
- **Strengthen Communities**: Create connections between neighbors and local experts
- **Support Sustainability**: Promote circular economy principles through practical action
- **Advocate for Change**: Provide data to support right-to-repair legislation and policies

## License

This project is open source and available under the MIT License.

## Contact

For questions, suggestions, or collaboration opportunities, please open an issue on GitHub or contact the development team.

---

*Building sustainable communities through collaborative repair and skill sharing.*