# FundFlow 💰

**Democratic Quadratic Funding for the Stacks Ecosystem**

FundFlow is a cutting-edge quadratic funding platform built on Stacks, empowering communities to fund public goods democratically. By leveraging Bitcoin-secured smart contracts and quadratic matching algorithms, FundFlow ensures fair resource allocation that amplifies grassroots support over large individual donations.

## 🌟 What is Quadratic Funding?

Quadratic funding is a mathematically optimal mechanism for funding public goods in democratic communities. The key principle:

- **Many small donations > Few large donations**
- Matching funds favor proposals with broad community support
- The formula values the *number of backers* more than the *amount donated*
- Creates optimal outcomes that reflect true community preferences

## ✨ Features

- **Launch Campaigns**: Create time-bound funding campaigns with customizable durations
- **Matching Pools**: Sponsors can contribute to matching pools that amplify community donations
- **Submit Proposals**: Anyone can propose projects seeking community funding
- **Donate with STX**: Support proposals you believe in with Stacks tokens
- **Quadratic Matching**: Automatic calculation rewards broad grassroots support
- **Bitcoin-Secured**: All transactions inherit Bitcoin's security through Stacks PoX
- **Fully Transparent**: Every donation and distribution is verifiable on-chain

## 🏗️ Architecture

### Smart Contract Components

**Funding Campaigns**
- Time-based campaigns with start and end block heights
- Matching pools funded by sponsors, foundations, or DAOs
- Support multiple proposals per campaign

**Proposals**
- Community-submitted projects seeking funding
- Track total donations and unique backer count
- Managed by proposal creators

**Donations**
- One donation per address per proposal (Sybil resistance V1)
- Funds held securely in contract until campaign completion
- Complete transparency for all backers

**Matching Algorithm**
- Quadratic formula: `√(backer_count) × base_amount`
- Fair distribution from matching pool
- Prevents plutocratic influence in funding decisions

## 📖 Usage Guide

### Launching a Campaign

```clarity
(contract-call? .fundflow launch-campaign 
  "Innovation Grant Q1 2025" 
  "Fund groundbreaking projects on Stacks"
  u8640)  ;; Duration: ~60 days in blocks
```

### Contributing to Matching Pool

```clarity
(contract-call? .fundflow fund-matching-pool 
  u1          ;; campaign-id
  u100000000) ;; 100 STX in microSTX
```

### Submitting a Proposal

```clarity
(contract-call? .fundflow submit-proposal
  u1  ;; campaign-id
  "DeFi Lending Protocol"
  "Building next-gen lending infrastructure on Stacks")
```

### Donating to a Proposal

```clarity
(contract-call? .fundflow donate
  u1        ;; campaign-id
  u1        ;; proposal-id
  u10000000) ;; 10 STX
```

### Claiming Funds (Proposal Creators)

```clarity
(contract-call? .fundflow claim-funds
  u1  ;; campaign-id
  u1) ;; proposal-id
```

## 🔒 Security Features

- **One donation per address**: Prevents basic gaming through multiple small donations
- **Time-locked campaigns**: Donations only accepted during active campaign period
- **Creator-only claims**: Only proposal creators can claim their raised funds
- **Completion required**: Campaigns must be completed before fund distribution
- **Contract-secured funds**: All STX held in contract until legitimate claim

## 🛣️ Roadmap

### Phase 1: Core Platform ✅
- Basic quadratic funding implementation
- Single donation per address
- Campaign and proposal management

### Phase 2: Enhanced QF Algorithm 🔄
- Full quadratic calculation: sum of √(individual donations)
- Optimized matching distribution across all proposals
- Advanced analytics for campaign performance

### Phase 3: Sybil Resistance 🔜
- BrightID integration
- Gitcoin Passport support
- Proof of Personhood mechanisms

### Phase 4: Extended Features 📅
- Multi-token support (SIP-010 fungible tokens)
- NFT rewards for top backers
- Recurring campaigns
- Grant milestone tracking

### Phase 5: Ecosystem Integration 🌐
- DAO governance integration
- Cross-chain bridging support
- Mobile app (iOS & Android)
- Advanced analytics dashboard

## 🤝 Contributing

We welcome contributions! Here's how you can help:

1. **Fork** the repository
2. **Create** a feature branch (`git checkout -b feature/awesome-feature`)
3. **Commit** your changes (`git commit -m 'Add awesome feature'`)
4. **Push** to the branch (`git push origin feature/awesome-feature`)
5. **Open** a Pull Request

### Development Guidelines
- Write clear, documented code
- Add tests for new features
- Follow Clarity best practices
- Update documentation
