# GreenThumb - Decentralized Gardening Community Platform

A blockchain-based gardening tracking and rewards platform built on the Stacks blockchain using Clarity smart contracts. GreenThumb enables gardeners to log harvests, share garden plots, and earn tokens through consistent cultivation efforts.

## Overview

GreenThumb combines gardening passion with blockchain technology to create a decentralized community where users are rewarded for their horticultural achievements. The platform issues GTT (GreenThumb Garden Tokens) as incentives for various gardening activities.

## Features

### Core Functionality

- **Gardener Profiles**: Create and manage personalized gardening profiles
- **Garden Plots**: Share and document garden setups and locations
- **Harvest Logging**: Track individual harvests with detailed metrics
- **Garden Reviews**: Review and rate community garden plots
- **Badge System**: Unlock achievements based on gardening activity
- **Token Rewards**: Earn GTT tokens for participation and milestones

### Token Economics

- **Token Name**: GreenThumb Garden Token (GTT)
- **Decimals**: 6
- **Max Supply**: 42,000 GTT
- **Reward Structure**:
  - Harvest Log (standard): 1.7 GTT
  - Harvest Log (large yield bonus): +1.0 GTT
  - Garden Plot Creation: 2.3 GTT
  - Badge Achievement: 8.2 GTT

## Smart Contract Architecture

### Data Maps

#### gardener-profiles
Stores user profile information including:
- Nickname (display name)
- Preferred gardening method (organic, hydroponic, permaculture, container, traditional)
- Harvest and garden statistics
- Skill rating (1-5)
- Registration timestamp

#### garden-plots
Tracks garden plots created by users:
- Plot title and location
- Environment type (indoor, outdoor, greenhouse, balcony, rooftop)
- Main crop information
- Maintenance level (low, medium, high)
- Creator information
- Harvest statistics and success ratings

#### harvest-records
Records individual harvest activities:
- Garden plot reference
- Crop details and yield amount (in grams)
- Growth technique used
- Organic certification status
- Harvest notes and timestamp

#### garden-reviews
Stores community reviews of gardens:
- Rating score (1-10)
- Feedback text and productivity assessment
- Helpful vote counts
- Review timestamp

#### gardener-badges
Tracks achievement badges:
- Badge type identifier
- Unlock timestamp
- Harvest count at achievement

## Public Functions

### Garden Management

#### `create-garden-plot`
```clarity
(create-garden-plot 
  (plot-title (string-ascii 36))
  (plot-location (string-ascii 32))
  (environment-type (string-ascii 12))
  (main-crop (string-ascii 24))
  (maintenance-level (string-ascii 8)))
```
Creates a new garden plot. Awards 2.3 GTT to the creator.

**Requirements**:
- Plot title must be non-empty
- Location must be specified
- Main crop must be defined
- Valid environment type and maintenance level

### Harvest Tracking

#### `record-harvest`
```clarity
(record-harvest
  (garden-ref uint)
  (crop-type (string-ascii 20))
  (yield-amount uint)
  (growth-technique (string-ascii 16))
  (harvest-notes (string-ascii 96))
  (organic-grown bool))
```
Logs a harvest activity. Awards 1.7 GTT base reward, plus 1.0 GTT bonus for yields over 50 grams.

**Requirements**:
- Garden plot must exist
- Crop type must be specified
- Yield amount must be greater than 0
- Valid growth technique

### Community Features

#### `submit-garden-review`
```clarity
(submit-garden-review
  (garden-ref uint)
  (score uint)
  (feedback-text (string-ascii 160))
  (productivity-level (string-ascii 8)))
```
Submit feedback for a garden plot.

**Requirements**:
- Garden must exist
- Score between 1-10
- Non-empty feedback text
- One review per user per garden

#### `mark-helpful`
```clarity
(mark-helpful (garden-ref uint) (reviewer principal))
```
Vote a review as helpful.

**Requirements**:
- Review must exist
- Cannot vote for own review

### Profile Management

#### `set-nickname`
```clarity
(set-nickname (new-nickname (string-ascii 24)))
```
Updates user's display nickname.

#### `set-garden-method`
```clarity
(set-garden-method (new-method (string-ascii 12)))
```
Updates preferred gardening method.

### Badge System

#### `claim-badge`
```clarity
(claim-badge (badge-type (string-ascii 12)))
```
Claim an achievement badge. Awards 8.2 GTT.

**Available Badges**:
- `harvester-30`: Complete 30 harvests
- `planner-5`: Create 5 garden plots

## Read-Only Functions

- `get-name()`: Returns token name
- `get-symbol()`: Returns token symbol
- `get-decimals()`: Returns token decimals
- `get-balance(account)`: Returns GTT balance for a user
- `get-gardener-profile(gardener)`: Returns gardener profile data
- `get-garden-plot(garden-id)`: Returns garden plot details
- `get-harvest-record(harvest-id)`: Returns harvest log details
- `get-garden-review(garden-ref, reviewer)`: Returns review details
- `get-badge(gardener, badge-type)`: Returns badge status

## Error Codes

- `u100`: Owner-only operation
- `u101`: Resource not found
- `u102`: Duplicate entry (already exists)
- `u103`: Unauthorized access
- `u104`: Invalid input parameters

## Usage Examples

### Creating a Garden Plot

```clarity
(contract-call? .greenthumb create-garden-plot 
  "Backyard Veggie Garden"     ;; plot-title
  "Portland, OR"               ;; plot-location
  "outdoor"                    ;; environment-type
  "Tomatoes and Peppers"       ;; main-crop
  "medium")                    ;; maintenance-level
```

### Logging a Harvest

```clarity
(contract-call? .greenthumb record-harvest
  u1                           ;; garden-ref
  "Cherry Tomatoes"            ;; crop-type
  u250                         ;; yield-amount (250 grams)
  "seed"                       ;; growth-technique
  "Great harvest! Perfect ripeness." ;; harvest-notes
  true)                        ;; organic-grown
```

### Claiming a Badge

```clarity
(contract-call? .greenthumb claim-badge "harvester-30")
```

## Development

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity development environment
- Stacks wallet for deployment

### Testing

Run unit tests with Clarinet:
```bash
clarinet test
```

### Deployment

Deploy to testnet:
```bash
clarinet deploy --testnet
```

Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

## Security Considerations

- Token minting enforces maximum supply cap
- Profile initialization uses safe defaults
- Comprehensive input validation on all public functions
- Protection against duplicate entries
- Self-voting prevention in review system
- Immutable harvest and garden records

## Future Enhancements

- Seasonal challenges and competitions
- Seed exchange marketplace
- Weather data integration
- Pest and disease tracking
- Garden planning tools
- NFT badges for rare achievements
- Social features (following, messaging)
- Photo uploads for harvests
- Token staking for premium features
- Integration with IoT garden sensors

## Use Cases

### Home Gardeners
- Track harvest yields over time
- Document successful growing techniques
- Share garden layouts with the community
- Earn rewards for consistent cultivation

### Urban Farmers
- Showcase productive small-space gardens
- Review community garden plots
- Build reputation through quality harvests
- Connect with local growers

### Permaculture Practitioners
- Document long-term garden evolution
- Share sustainable growing methods
- Earn recognition for organic practices
- Teach through detailed harvest logs

### Garden Educators
- Create educational garden demonstrations
- Track student progress through shared plots
- Build teaching resources through reviews
- Incentivize learning with token rewards

## License

MIT License - See LICENSE file for details

## Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch
3. Add tests for new functionality
4. Ensure all tests pass
5. Submit a pull request

## Support

For questions and support:
- Create an issue in the repository
- Join our Discord community
- Check documentation at docs.greenthumb.garden

## Acknowledgments

Built on Stacks blockchain using Clarity smart contracts. Inspired by the growing movement toward sustainable, community-driven gardening and food production.
