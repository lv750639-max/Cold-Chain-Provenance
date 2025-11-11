## Overview

This PR introduces two smart contracts for blockchain-based cold chain tracking with NFT-anchored shipment data and automatic bond slashing for temperature breaches.

## Contracts Added

### shipment-passport.clar (259 lines)
NFT shipment tracking contract:
- SIP-009 compatible NFT per shipment
- Merkle root anchoring for IoT data
- Complete custody event logging
- Temperature threshold tracking
- Shipment status management
- Multi-party participant support

**Public Functions:**
- `mint-shipment` - Create new shipment NFT
- `transfer-custody` - Transfer shipment ownership
- `anchor-data-root` - Anchor device data Merkle roots
- `update-status` - Update shipment status
- `complete-shipment` - Mark shipment delivered

### parametric-slasher.clar (270 lines)
Bond slashing and refund contract:
- Carrier bond deposits and management
- Breach reporting with severity levels
- Automatic slash calculation (25%/50%/100%)
- Distribution: 70% buyer, 20% shipper, 10% platform
- Bond release for compliant deliveries

**Public Functions:**
- `deposit-bond` - Carrier deposits bond
- `report-breach` - Report temperature violation
- `process-slash` - Execute slashing and refunds
- `release-bond` - Return bond after delivery

## Testing Status

✅ `clarinet check` passes with 0 errors
⚠️ 24 warnings for unchecked data (expected)

## Features

- NFT-based shipment passports
- Cryptographic data anchoring
- Custody chain tracking
- Parametric breach detection
- Automatic financial penalties
- Buyer protection refunds

## GitHub Repository

https://github.com/lv750639-max/Cold-Chain-Provenance
