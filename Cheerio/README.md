# Cheerio Smart Contract

A decentralized fan support platform built on the Stacks blockchain that enables fans to send cryptocurrency "cheers" (STX tokens) to performers and artists with personalized messages.

## Overview

Cheerio creates a direct connection between fans and performers, allowing fans to show their support through monetary contributions while performers can claim their earnings on-demand. The platform takes a small service commission to maintain operations.

## Features

### Core Functionality
- **Give Cheers**: Fans can send STX tokens to performers with custom messages (up to 280 characters)
- **Claim Earnings**: Performers can claim their earnings from received cheers
- **Batch Claiming**: Performers can claim multiple cheers in a single transaction
- **Real-time Statistics**: Track total cheers, earnings, and platform metrics

### Platform Management
- **Configurable Commission**: Admin can adjust service commission rates (max 10%)
- **Platform Control**: Admin can activate/deactivate the platform
- **Emergency Recovery**: Admin emergency fund withdrawal capability
- **Commission Collection**: Admin can collect accumulated service commissions

## Smart Contract Details

### Constants
- `platform-admin`: The contract deployer (admin address)
- Error codes for various failure scenarios (200-210)

### Key Variables
- `service-commission-rate`: Platform commission (default: 3% = 300 basis points)
- `total-cheers-given`: Total number of cheers sent on the platform
- `total-service-commissions`: Accumulated platform commissions
- `platform-active`: Platform operational status

## Usage Guide

### For Fans

#### Giving a Cheer
```clarity
(contract-call? .crowdcheer give-cheer performer-address cheer-amount "Your message here")
```

**Parameters:**
- `performer-address`: Stacks address of the performer
- `cheer-amount`: Amount in microSTX (1 STX = 1,000,000 microSTX)
- `message`: Personal message (max 280 characters)

**Requirements:**
- Platform must be active
- Cheer amount must be greater than 0
- Fan must have sufficient STX balance
- Fan cannot cheer themselves

### For Performers

#### Claiming a Single Cheer
```clarity
(contract-call? .crowdcheer claim-cheer cheer-id)
```

#### Claiming Multiple Cheers
```clarity
(contract-call? .crowdcheer batch-claim-cheers (list u1 u2 u3 u4 u5))
```

**Requirements:**
- Only the designated performer can claim their cheers
- Cheers can only be claimed once

### Read-Only Functions

#### Get Cheer Information
```clarity
(contract-call? .crowdcheer get-cheer-info cheer-id)
```

#### Get Performer Statistics
```clarity
(contract-call? .crowdcheer get-performer-cheer-count performer-address)
(contract-call? .crowdcheer get-performer-total-earned performer-address)
```

#### Get Fan Statistics
```clarity
(contract-call? .crowdcheer get-fan-total-given fan-address)
```

#### Get Platform Information
```clarity
(contract-call? .crowdcheer get-service-commission-rate)
(contract-call? .crowdcheer get-total-cheers-given)
(contract-call? .crowdcheer is-platform-active)
```

## Economic Model

### Commission Structure
- **Default Rate**: 3% of each cheer amount
- **Maximum Rate**: 10% (enforced by contract)
- **Calculation**: Service commission is deducted before performer earnings

### Example Transaction
- Fan sends: 1 STX (1,000,000 microSTX)
- Service commission (3%): 0.03 STX (30,000 microSTX)
- Performer receives: 0.97 STX (970,000 microSTX)

## Data Structures

### Cheer Record
```clarity
{
  fan: principal,
  performer: principal,
  cheer-amount: uint,
  fan-message: (string-ascii 280),
  block-height: uint,
  claimed: bool
}
```

### Tracking Maps
- `fan-cheers`: Maps cheer IDs to cheer records
- `performer-cheer-count`: Maps performer addresses to cheer counts
- `performer-total-earned`: Maps performer addresses to total earnings
- `fan-total-given`: Maps fan addresses to total amounts given

## Admin Functions

### Update Commission Rate
```clarity
(contract-call? .crowdcheer update-service-commission-rate new-rate)
```

### Platform Control
```clarity
(contract-call? .crowdcheer deactivate-platform)
(contract-call? .crowdcheer activate-platform)
```

### Financial Management
```clarity
(contract-call? .crowdcheer collect-service-commissions)
(contract-call? .crowdcheer emergency-fund-recovery)
```

## Error Codes

| Code | Error | Description |
|------|-------|-------------|
| 200 | `err-admin-only` | Function restricted to admin |
| 201 | `err-invalid-cheer-amount` | Cheer amount must be > 0 |
| 202 | `err-insufficient-funds` | Fan lacks sufficient STX balance |
| 203 | `err-cheer-not-found` | Cheer ID doesn't exist |
| 204 | `err-already-claimed` | Cheer already claimed by performer |
| 205 | `err-access-denied` | Unauthorized access to cheer |
| 206 | Platform inactive | Platform is deactivated |
| 207 | Self-cheer prohibited | Cannot cheer yourself |
| 208 | Invalid commission rate | Rate exceeds 10% maximum |
| 209 | No commissions to collect | Zero commission balance |
| 210 | No funds to recover | Zero platform balance |

## Events

The contract emits events for key actions:

### Cheer Given
```clarity
{
  event: "cheer-given",
  cheer-id: uint,
  fan: principal,
  performer: principal,
  cheer-amount: uint,
  performer-earnings: uint,
  service-commission: uint,
  fan-message: string
}
```

### Cheer Claimed
```clarity
{
  event: "cheer-claimed",
  cheer-id: uint,
  performer: principal,
  earnings: uint
}
```

## Security Features

### Access Control
- Admin-only functions for platform management
- Performer-only access to their cheer claims
- Self-cheer prevention

### Financial Safety
- Balance validation before transfers
- Immutable cheer records after creation
- Emergency fund recovery for admin
- Commission rate caps (maximum 10%)

### State Protection
- Prevention of double-claiming
- Platform deactivation capability
- Comprehensive error handling

## Development & Deployment

### Prerequisites
- Stacks blockchain development environment
- Clarity smart contract knowledge
- STX tokens for testing and deployment

### Testing Considerations
- Test with various cheer amounts and commission rates
- Verify batch claiming functionality
- Test admin functions and access controls
- Validate error conditions and edge cases

## Use Cases

### Content Creators
- Musicians receiving support during live streams
- Artists getting appreciation for digital artwork
- Podcasters receiving listener donations

### Live Events
- Concert audience showing appreciation
- Comedy show tip collection
- Speaker appreciation at conferences

### Digital Platforms
- Streaming platform integration
- Social media tipping systems
- Gaming platform creator support

## Limitations

- Maximum message length: 280 characters
- Batch claiming limited to 50 cheers per transaction
- Platform dependency on admin for major changes
- STX blockchain transaction fees apply

## Future Enhancements

Potential improvements could include:
- Multi-token support beyond STX
- Scheduled/recurring cheer functionality
- Performer verification system
- Advanced analytics and reporting
- Decentralized governance mechanisms

## Support & Community

For questions, suggestions, or contributions:
- Review the smart contract code for implementation details
- Test thoroughly before mainnet deployment
- Consider security audits for production use
- Join the Stacks developer community for support