# StackBridge🌱

**A decentralized staking protocol that transforms Bitcoin DeFi into a net-positive force for the environment**

StackBridge bridges the gap between crypto staking and real-world environmental impact by funding verified carbon offset projects and renewable energy Bitcoin mining initiatives through transparent, on-chain mechanisms.

## 🌍 Vision

To create a transparent, verifiable bridge between capital stakers and climate-positive Bitcoin initiatives, making environmental sustainability accessible and rewarding for the average crypto user.

## 🚀 How It Works

1. **Stake STX**: Users stake their STX tokens into the EcoStack protocol
2. **Fund Environmental Projects**: Staked funds are used to purchase verified carbon credits and fund renewable energy projects
3. **Earn Rewards**: Users receive yield generated from the environmental impact of their contributions
4. **Verify Impact**: Oracle integration provides transparent, on-chain proof of carbon credit retirement and environmental metrics
5. **Track Personal Impact**: Each staker can see exactly how much CO2 their stake has helped retire

## 🏗️ Architecture

### Smart Contract Components

- **Staking Contract**: Core staking mechanism with 7-day unbonding period
- **Reward Distribution**: Linear reward calculation based on stake amount and duration
- **Treasury Management**: Secure fund management for environmental project funding
- **Oracle Integration**: Verifiable off-chain environmental data brought on-chain
- **Impact Tracking**: Immutable record of carbon credit retirement events

### Key Features

- ✅ **Minimum 1 STX stake** requirement
- ✅ **7-day unbonding period** for security
- ✅ **10% protocol fee** for sustainability
- ✅ **Emergency pause/unpause** controls
- ✅ **Multi-project support** with individual tracking
- ✅ **Verra registry integration** for verified carbon credits
- ✅ **User impact calculation** based on proportional stake

## 📊 Key Metrics

The protocol tracks several important metrics:

- **Total Value Locked (TVL)** in STX
- **Tonnes of CO2 Equivalent retired**
- **Number of unique stakers**
- **Total rewards distributed**
- **Active environmental projects funded**

## 🔧 Development Setup

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Stacks smart contract development environment
- [Node.js](https://nodejs.org/) - For testing and frontend development
- [Hiro Wallet](https://wallet.hiro.so/) - For interacting with the protocol

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd EcoStack

# Install dependencies
cd ecostack
npm install

# Run tests
npm test
```

### Project Structure

```
EcoStack/
├── ecostack/
│   ├── contracts/
│   │   └── eco-stack.clar          # Main smart contract
│   ├── tests/
│   │   └── eco-stack.test.ts       # Contract tests
│   ├── settings/
│   │   ├── Devnet.toml
│   │   ├── Testnet.toml
│   │   └── Mainnet.toml
│   ├── Clarinet.toml               # Clarinet configuration
│   └── package.json
├── prd.md                          # Product Requirements Document
└── README.md
```

## 🔍 Smart Contract Functions

### Staking Functions

- `stake(amount)` - Stake STX tokens (minimum 1 STX)
- `initiate-unstake(amount)` - Begin unstaking process
- `complete-unstake()` - Complete unstaking after unbonding period

### Reward Functions

- `claim-rewards()` - Claim accumulated staking rewards
- `get-pending-rewards(staker)` - View pending rewards for a staker

### Environmental Impact

- `add-carbon-project(name, verification-hash)` - Add new carbon offset project
- `record-impact-event(project-id, co2-amount, verification-data, verra-id)` - Record carbon credit retirement
- `calculate-user-impact(staker)` - Calculate CO2 impact for individual staker
- `get-total-environmental-impact()` - Get protocol-wide environmental metrics

### Oracle Functions

- `set-oracle-address(oracle)` - Set authorized oracle address (owner only)
- `fund-project(project-id, amount)` - Fund specific environmental project

### Read-Only Functions

- `get-stake(staker)` - Get staking information for user
- `get-total-staked()` - Get total STX staked in protocol
- `get-carbon-project(project-id)` - Get details of carbon offset project
- `get-protocol-status()` - Get overall protocol status

## 🧪 Testing

The project includes comprehensive tests covering:

- Staking and unstaking functionality
- Reward distribution mechanisms
- Oracle integration
- Impact tracking
- Error handling and edge cases

Run tests with:

```bash
clarinet test
```

## 🚦 Deployment

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`
2. Deploy using Clarinet:

```bash
clarinet deploy --testnet
```

### Mainnet Deployment

1. Ensure thorough testing on testnet
2. Complete security audit
3. Configure mainnet settings in `settings/Mainnet.toml`
4. Deploy to mainnet:

```bash
clarinet deploy --mainnet
```

## 🛡️ Security Considerations

- **Smart Contract Audit**: Contract should undergo professional security audit before mainnet deployment
- **Oracle Security**: Robust oracle validation to prevent data manipulation
- **Emergency Controls**: Owner can pause protocol in case of emergencies
- **Unbonding Period**: 7-day delay prevents flash loan attacks
- **Access Controls**: Critical functions restricted to authorized addresses

## 🌱 Environmental Partnerships

EcoStack partners with verified environmental projects through:

- **Verra Registry**: Internationally recognized carbon credit standard
- **Gold Standard**: Premium voluntary carbon credits
- **Renewable Energy Projects**: Direct funding of Bitcoin mining renewable energy infrastructure

## 📈 Roadmap

### Phase 1 (MVP) ✅

- Core staking mechanism
- Basic reward distribution
- Single carbon project integration
- Oracle implementation

### Phase 2 (Future)

- Stablecoin (USDA) staking pools
- Governance token (ECOS) launch
- Multiple project types
- Impact NFTs for stakers
- Enhanced analytics dashboard

### Phase 3 (Long-term)

- Cross-chain integration
- Institutional partnerships
- Carbon market trading features
- DeFi protocol integrations

## 🤝 Contributing

We welcome contributions! Please:

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 📞 Support

- **Documentation**: [Link to docs]
- **Discord**: [Community server]
- **Twitter**: [@EcoStackDeFi]
- **Email**: support@ecostack.finance

## ⚠️ Disclaimer

EcoStack is experimental DeFi software. Users should understand the risks involved with smart contracts and DeFi protocols. Environmental impact verification depends on third-party oracles and carbon credit registries. Past performance does not guarantee future results.

---

**Built with 💚 for a sustainable Bitcoin future**
