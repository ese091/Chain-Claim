# ChainClaim

> Decentralized Reputation and Identity on Bitcoin

ChainClaim is a protocol built on the Stacks blockchain that enables users to create, verify, and manage verifiable credentials and reputation scores, all anchored to Bitcoin's security.

## Overview

ChainClaim provides a trustless infrastructure for digital identity and reputation management. Users can issue claims about themselves or others, endorse claims to build trust, and accumulate reputation scores based on community validation.

## Features

- **Decentralized Identity**: Register and manage your on-chain profile
- **Verifiable Claims**: Issue and verify credentials and attestations
- **Reputation System**: Build reputation through community endorsements
- **Claim Revocation**: Issuers can revoke invalid or outdated claims
- **Expiration Support**: Set time-based expiration for temporary credentials
- **Self-Sovereign**: Users own and control their identity data

## Use Cases

- **Professional Credentials**: Verify employment history, skills, and certifications
- **Educational Records**: Issue and verify academic achievements
- **Community Reputation**: Build trust within DAOs and online communities
- **KYC/Compliance**: Privacy-preserving identity verification
- **Social Proof**: Endorsements and testimonials on-chain
- **Access Control**: Gate content or services based on verified claims

## Smart Contract Functions

### User Profile Management

#### `register-profile`
Register a new user profile with username and bio.

```clarity
(register-profile "satoshi" u"Bitcoin creator")
```

#### `update-profile`
Update your existing profile information.

```clarity
(update-profile "new_username" u"Updated bio")
```

#### `get-profile`
Retrieve a user's profile information.

```clarity
(get-profile 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Claim Management

#### `issue-claim`
Issue a claim about a subject. Can be used by third parties to attest to someone's credentials.

```clarity
(issue-claim 
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7  ;; subject
    "employment"                                  ;; claim-type
    u"Senior Developer at Acme Corp"              ;; claim-data
    (some u1000000)                               ;; expires-at (optional)
)
```

#### `self-issue-claim`
Issue a claim about yourself.

```clarity
(self-issue-claim 
    "skill" 
    u"Expert in Clarity smart contracts"
)
```

#### `revoke-claim`
Revoke a claim you previously issued.

```clarity
(revoke-claim u1)  ;; claim-id
```

#### `get-claim`
Retrieve claim details by ID.

```clarity
(get-claim u1)
```

#### `is-claim-valid`
Check if a claim is currently valid (not revoked and not expired).

```clarity
(is-claim-valid u1)
```

### Endorsement System

#### `endorse-claim`
Endorse another user's claim to boost their reputation.

```clarity
(endorse-claim u1 u"Confirmed, worked together on multiple projects")
```

#### `get-endorsement`
Retrieve endorsement details.

```clarity
(get-endorsement u1 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Reputation Queries

#### `get-reputation-score`
Get a user's total reputation score.

```clarity
(get-reputation-score 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

#### `get-user-claim-count`
Get the total number of claims for a user.

```clarity
(get-user-claim-count 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

## Installation & Setup

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet (for testnet/mainnet deployment)

### Local Development

1. Clone the repository:
```bash
git clone https://github.com/ese091/Chain-Claim.git
cd chainclaim
```

2. Initialize Clarinet project (if not already done):
```bash
clarinet new chainclaim
```

3. Add the contract to your project:
```bash
# Copy the contract to contracts/chainclaim.clar
```

4. Run tests:
```bash
clarinet test
```

5. Check the contract:
```bash
clarinet check
```

6. Start local console:
```bash
clarinet console
```

## Roadmap

- [ ] Multi-signature claims (require multiple issuers)
- [ ] Claim templates and schemas
- [ ] Privacy-preserving zero-knowledge proofs
- [ ] Integration with Bitcoin DID standards
- [ ] Reputation decay mechanisms
- [ ] Claim marketplace and verification services
- [ ] Mobile SDK for easy integration
- [ ] Web interface for non-technical users