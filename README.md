# Cold Chain Provenance

A blockchain-based cold chain tracking system for pharmaceutical and food shipments that uses NFTs to anchor device data and automatically slashes bonds or refunds buyers when temperature thresholds are breached.

## Overview

Cold Chain Provenance provides transparent, immutable tracking of temperature-sensitive shipments with financial consequences for violations. The system combines NFT-based shipment passports with parametric insurance mechanisms to ensure compliance with cold chain requirements.

## System Architecture

### Smart Contracts

1. **shipment-passport** - NFT Shipment Tracking Contract
   - Creates unique NFT for each shipment
   - Anchors IoT device data roots on-chain
   - Records custody transfer events
   - Maintains complete shipment history
   - Tracks temperature probe readings
   - Stores shipment metadata and routes

2. **parametric-slasher** - Bond Slashing & Refund Contract
   - Manages carrier bond deposits
   - Monitors verified temperature breaches
   - Automatically slashes bonds on violations
   - Refunds buyers when thresholds exceeded
   - Enforces cold chain compliance
   - Calculates and distributes penalties

## Key Features

- **NFT Shipment Passports**: Each shipment gets a unique, transferable NFT
- **Data Anchoring**: IoT device data roots stored immutably on-chain
- **Custody Tracking**: Complete chain of custody from origin to destination
- **Automated Slashing**: Instant bond forfeiture on verified breaches
- **Buyer Protection**: Automatic refunds when violations occur
- **Threshold Monitoring**: Real-time temperature compliance verification
- **Audit Trail**: Immutable history of all events and readings
- **Financial Incentives**: Economic penalties enforce cold chain integrity

## How It Works

### Shipment Creation

1. **NFT Minting**: Shipper creates shipment NFT with metadata
2. **Bond Deposit**: Carrier deposits bond to guarantee compliance
3. **Device Registration**: IoT temperature sensors registered to shipment
4. **Route Definition**: Origin, destination, and temperature thresholds set

### During Transit

1. **Temperature Monitoring**: IoT devices continuously record temperatures
2. **Data Anchoring**: Device data roots periodically anchored on-chain
3. **Custody Events**: Each transfer of custody recorded to NFT
4. **Breach Detection**: System monitors for threshold violations
5. **Real-time Alerts**: Stakeholders notified of status changes

### Upon Violation

1. **Breach Verification**: Temperature data verified against thresholds
2. **Bond Slashing**: Carrier bond automatically slashed
3. **Buyer Refund**: Affected buyers receive proportional refunds
4. **Penalty Distribution**: Slashed amounts distributed per rules
5. **NFT Updated**: Violation status recorded to shipment passport

### Successful Delivery

1. **Final Custody Transfer**: Delivery confirmed on-chain
2. **Bond Release**: Carrier bond returned in full
3. **Shipment Closure**: NFT marked as delivered
4. **Data Finalization**: Complete temperature history sealed

## Use Cases

### Pharmaceutical Cold Chain

- **Vaccine Distribution**: Maintain 2-8°C for COVID vaccines
- **Biologics**: Protect temperature-sensitive treatments
- **Clinical Trials**: Ensure sample integrity
- **Hospital Supply Chains**: Track high-value medications

### Food Supply Chain

- **Frozen Foods**: Maintain -18°C or below
- **Fresh Produce**: Monitor optimal temperature ranges
- **Seafood**: Track from boat to restaurant
- **Dairy Products**: Ensure freshness and safety

### High-Value Goods

- **Art & Antiques**: Climate-controlled transport
- **Electronics**: Prevent heat/cold damage
- **Chemicals**: Maintain storage specifications
- **Specialty Items**: Custom threshold monitoring

## Technical Implementation

### Shipment Passport NFT

**Data Structure:**
- Unique shipment ID
- Shipper and carrier principals
- Origin and destination
- Temperature thresholds (min/max)
- Device data roots (Merkle roots)
- Custody event log
- Current status
- Metadata URI

**Functions:**
- Mint new shipment NFT
- Transfer custody
- Anchor device data
- Record temperature readings
- Update shipment status
- Query shipment history

### Parametric Slasher

**Bond Management:**
- Deposit bond (carrier)
- Lock bond to shipment
- Calculate slash amount
- Execute bond slashing
- Distribute penalties
- Release remaining bond

**Breach Processing:**
- Verify temperature data
- Calculate violation severity
- Determine slash percentage
- Process buyer refunds
- Update violation records
- Emit breach events

**Refund Logic:**
- Calculate refund amounts
- Verify buyer eligibility
- Process automatic refunds
- Track refund history
- Handle partial shipments

## Economic Model

### Bond Requirements

- **Minimum Bond**: Based on shipment value
- **Dynamic Sizing**: Scaled by distance and duration
- **Currency**: STX tokens
- **Lock Period**: From pickup to delivery confirmation

### Slashing Mechanisms

- **Minor Breach** (1-3°C over): 25% bond slash
- **Moderate Breach** (3-5°C over): 50% bond slash
- **Major Breach** (>5°C over): 100% bond slash
- **Duration Factor**: Extended violations increase penalty

### Refund Distribution

- **Buyer Refund**: 70% of slashed amount
- **Platform Fee**: 10% of slashed amount
- **Shipper Compensation**: 20% of slashed amount

## Data Anchoring

### IoT Device Integration

- Devices record temperature every 5-15 minutes
- Data aggregated into hourly Merkle trees
- Merkle roots anchored on-chain periodically
- Full data stored off-chain (IPFS/Arweave)
- Proofs verifiable against on-chain roots

### Verification Process

1. Temperature reading taken by device
2. Reading added to local Merkle tree
3. Hourly root calculated
4. Root submitted to blockchain
5. Breach detected if reading exceeds threshold
6. Merkle proof validates specific reading

## Security Considerations

- **Bond Security**: Carrier bonds held in escrow
- **Data Integrity**: Cryptographic anchoring prevents tampering
- **Access Control**: Only authorized parties can update
- **Dispute Resolution**: On-chain proof system
- **Fraud Prevention**: Device registration and validation
- **Financial Safety**: Atomic slashing and refund operations

## Compliance & Standards

- **FDA 21 CFR Part 11**: Electronic records compliance
- **WHO Temperature Monitoring**: Cold chain guidelines
- **GDP Guidelines**: Good Distribution Practice
- **HACCP**: Hazard Analysis Critical Control Points
- **ISO 23412**: Temperature recorders for transport

## Getting Started

### Prerequisites

- Clarinet installed
- Stacks wallet
- STX tokens
- IoT temperature sensors (optional for testing)

### Installation

```bash
git clone <repository-url>
cd Cold-Chain-Provenance
clarinet check
```

### Running Tests

```bash
clarinet test
```

## Contract Interaction

### Creating a Shipment

```clarity
(contract-call? .shipment-passport mint-shipment
  origin-location
  destination-location
  min-temp
  max-temp
  carrier
  bond-amount
)
```

### Depositing Bond

```clarity
(contract-call? .parametric-slasher deposit-bond
  shipment-id
  bond-amount
)
```

### Anchoring Data

```clarity
(contract-call? .shipment-passport anchor-data-root
  shipment-id
  merkle-root
  timestamp
)
```

### Processing Breach

```clarity
(contract-call? .parametric-slasher process-breach
  shipment-id
  temperature-reading
  merkle-proof
  severity
)
```

## Future Enhancements

- Multi-commodity support (humidity, light, shock)
- Insurance marketplace integration
- Automated device onboarding
- Mobile app for stakeholders
- Analytics dashboard
- Machine learning for predictive monitoring
- Integration with major logistics providers
- Cross-chain bridge for multi-blockchain support
- DAO governance for parameter adjustment
- Stablecoin support for international shipments

## Technical Stack

- **Blockchain**: Stacks
- **Smart Contract Language**: Clarity
- **Development Framework**: Clarinet
- **Testing**: Clarinet unit tests
- **NFT Standard**: SIP-009 compatible

## License

MIT

## Contributing

Contributions welcome! Please open issues or submit pull requests.

## Support

For questions or technical support, please open an issue in the repository.

## Acknowledgments

Built on Stacks blockchain for Bitcoin-secured smart contracts with guaranteed execution and transparent cold chain monitoring.
