# TrailBlazer

A Bitcoin-native achievement and recognition platform built on Stacks blockchain.

## Overview

TrailBlazer is a decentralized achievement system for managing pioneer profiles, tracking challenge completions, and distributing digital badges on-chain. The platform enables transparent recognition of accomplishments and immutable achievement records backed by Bitcoin's security.

## Features

- **Pioneer Enlistment**: Onboard new participants with initial trailblazer rankings
- **Challenge Management**: Expedition leaders can announce challenges with badge values and difficulty ratings
- **Progress Tracking**: Pioneers can embark on and conquer challenges with verified records on-chain
- **Badge Distribution**: Automatic allocation of digital badges upon challenge completion
- **Ranking System**: Dynamic scoring based on accumulated achievement tokens
- **Transparent Analytics**: Read-only functions for querying pioneer profiles, challenge details, and platform statistics

## Contract Functions

### Public Functions

#### `enlist-pioneer`
Initializes a new pioneer profile with default values.

**Returns:** `(ok true)` or error code

#### `announce-challenge (objective, badge-value, difficulty-rating)`
Creates a new challenge (expedition leader only).

**Parameters:**
- `objective`: Challenge objective (max 50 characters)
- `badge-value`: Badge value for completion
- `difficulty-rating`: Challenge difficulty metric

**Returns:** New challenge ID or error code

#### `embark-challenge (challenge-id)`
Starts progress tracking for a specific challenge.

**Parameters:**
- `challenge-id`: ID of the challenge to embark on

**Returns:** `(ok true)` or error code

#### `conquer-challenge (challenge-id, effort-rating)`
Completes a challenge and distributes badge.

**Parameters:**
- `challenge-id`: ID of the conquered challenge
- `effort-rating`: Effort metric

**Returns:** `{ badge, new-rank }` or error code

#### `showcase-badges`
Claims all accumulated badges from conquered challenges.

**Returns:** `{ showcased-badges, remaining-badges }` or error code

### Read-Only Functions

#### `get-pioneer-profile (pioneer)`
Retrieves complete profile data for a pioneer.

#### `get-challenge-info (challenge-id)`
Returns details about a specific challenge.

#### `get-pioneer-challenge-record (pioneer, challenge-id)`
Fetches progress and badge status for a pioneer's challenge.

#### `get-total-badges-awarded`
Returns total badges distributed across the platform.

## Data Structures

### Pioneer Profile
```clarity
{
  trailblazer-rank: uint,
  achievement-tokens: uint,
  badges-collected: uint,
  challenges-conquered: uint,
  last-expedition: uint
}
```

### Challenge
```clarity
{
  objective: (string-ascii 50),
  badge-value: uint,
  difficulty-rating: uint,
  is-active: bool
}
```

### Challenge Record
```clarity
{
  progress-status: uint,
  badge-granted: bool,
  completion-block: uint
}
```

## Error Codes

- `u401` - Unauthorized access (not expedition leader)
- `u402` - Insufficient progress
- `u403` - Invalid challenge ID
- `u404` - Badge already awarded
- `u405` - Challenge locked/inactive
- `u406` - Pioneer already enlisted
- `u407` - Pioneer not enlisted
- `u408` - Challenge not embarked

## Deployment

Deploy using Clarinet or Stacks CLI:

```bash
clarinet contract deploy trailblazer
```

## Use Cases

- **Developer Communities**: Recognize coding achievements and contributions
- **Fitness Apps**: Track and reward workout milestones with blockchain badges
- **Gaming Platforms**: Issue verifiable achievement badges for in-game accomplishments
- **Professional Networks**: Showcase career milestones with immutable credentials
- **Educational Programs**: Award digital badges for skill mastery and certifications

## Benefits

- **Immutable Records**: All achievements permanently secured by Bitcoin
- **Verifiable Badges**: Instant on-chain verification of accomplishments
- **Portable Achievements**: Pioneers own their badges across platforms
- **Transparent System**: Complete audit trail prevents fraudulent claims
- **Decentralized**: No central authority controlling achievement records

## Integration Examples

### Web3 Frontend
```javascript
// Enlist a new pioneer
await contractCall({
  contractAddress: 'SP...',
  contractName: 'trailblazer',
  functionName: 'enlist-pioneer',
  functionArgs: []
});

// Embark on a challenge
await contractCall({
  contractAddress: 'SP...',
  contractName: 'trailblazer',
  functionName: 'embark-challenge',
  functionArgs: [uintCV(challengeId)]
});

// Conquer a challenge
await contractCall({
  contractAddress: 'SP...',
  contractName: 'trailblazer',
  functionName: 'conquer-challenge',
  functionArgs: [uintCV(challengeId), uintCV(effortRating)]
});
```

## Badge Metadata

Badges can be enhanced with off-chain metadata stored on IPFS or Arweave, linked to the on-chain badge value. This allows for rich visual representations while maintaining the security of on-chain verification.

## Contributing

Contributions are welcome! Please open an issue or submit a pull request.
