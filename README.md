
## Overview

ScriptX is a decentralized copyright registration system built on the Stacks blockchain that enables writers, screenwriters, and content creators to timestamp and prove ownership of their creative works. By leveraging blockchain's immutability, ScriptX provides an irrefutable record of when a story, script, or creative work was created and who owns it.

## Problem Statement

Traditional copyright registration systems are:
- Slow and bureaucratic
- Expensive with high filing fees
- Limited to specific jurisdictions
- Difficult to prove timestamp accuracy
- Vulnerable to document tampering

ScriptX solves these problems by providing instant, verifiable, and permanent copyright records on the blockchain.

## Core Features

### 1. Script Registration
Writers can register their creative works by submitting:
- Script title and description
- Content hash (SHA-256) for verification
- Genre and work type classification
- Optional metadata (draft version, word count, etc.)

### 2. Ownership Verification
- Immutable ownership records tied to wallet addresses
- Blockchain timestamps proving creation date
- Public verification of copyright claims
- Transfer of ownership capabilities

### 3. Version Control
- Register multiple versions of the same work
- Track editing history and revisions
- Link related works (sequels, prequels, adaptations)
- Maintain complete provenance chain

### 4. Dispute Resolution
- Hash-based content verification
- Timestamp comparison for prior art claims
- Public audit trail for all registrations
- Cryptographic proof of authorship

## Technical Architecture

### Data Structures

**Script Registration:**
- Unique script ID (auto-incrementing)
- Owner principal (wallet address)
- Title (max 100 characters)
- Description (max 500 characters)
- Content hash (SHA-256)
- Registration timestamp (block height)
- Status (active, transferred, disputed)

**Version History:**
- Version number
- Parent script reference
- Modification timestamp
- Content hash for each version

### Key Functions

- `register-script`: Submit new copyright registration
- `verify-ownership`: Check who owns a specific script
- `transfer-ownership`: Transfer rights to another party
- `add-version`: Register a new version of existing work
- `verify-content`: Validate content hash matches registration
- `get-script-details`: Retrieve full registration information

## Usage Guide

### For Writers

1. **Register Your Work**
   - Calculate SHA-256 hash of your script
   - Call `register-script` with title, description, and hash
   - Receive unique script ID for future reference

2. **Prove Ownership**
   - Share your script ID publicly
   - Anyone can verify ownership and timestamp
   - Hash verification proves content authenticity

3. **Update Your Work**
   - Register new versions as you edit
   - Maintain complete version history
   - Link all versions to original registration

### For Verification

1. **Check Ownership**
   - Use script ID to query registration
   - Verify owner address and timestamp
   - Compare content hash if needed

2. **Validate Authenticity**
   - Hash the content in question
   - Compare against registered hash
   - Timestamp proves creation date

## Security Features

- **Immutability**: Once registered, records cannot be altered
- **Cryptographic Proof**: SHA-256 hashes ensure content integrity
- **Decentralization**: No single point of failure or control
- **Transparency**: All registrations are publicly verifiable
- **Privacy**: Only hash is stored, not actual content

## Project Structure

```
scriptx/
├── contracts/
│   └── scriptx.clar          # Main copyright registration contract
├── tests/
│   └── scriptx.test.ts       # Contract test suite
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── docs/
│   ├── commit-message.txt
│   ├── pr-title.txt
│   └── pr-description.md
├── Clarinet.toml
├── package.json
└── README.md
```

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js and npm (for testing)
- Stacks wallet for deployment

### Installation

```bash
# Clone the repository
git clone <repository-url>
cd scriptx

# Check contract syntax
clarinet check

# Run tests
npm test

# Deploy to devnet
clarinet deploy --devnet
```

### Development

```bash
# Create new contract
clarinet contract new <name>

# Check all contracts
clarinet check

# Open Clarinet console
clarinet console
```

## Use Cases

1. **Independent Writers**: Protect screenplay ideas before pitching to studios
2. **Novelists**: Timestamp chapters and manuscripts during writing process
3. **Journalists**: Prove publication dates for investigative stories
4. **Academic Writers**: Establish prior art for research papers
5. **Content Creators**: Protect podcast scripts, video scripts, and other media

## Advantages Over Traditional Systems

| Feature | Traditional Copyright | ScriptX |
|---------|---------------------|---------|
| Registration Time | Weeks to months | Instant |
| Cost | $35-$85+ per filing | Gas fees only (~$1) |
| Verification | Request official records | Public, instant lookup |
| Jurisdiction | Country-specific | Global blockchain |
| Proof of Date | Postmark/filing stamp | Immutable block height |
| Amendments | New filing required | Version control built-in |

## Future Enhancements

- Collaborative work registration (multiple authors)
- Royalty split agreements on-chain
- Integration with NFT marketplaces
- Anonymous registration options
- Bulk registration for series/collections
- Smart contract-based licensing agreements

## License

This project is open source and available under the MIT License.

## Contributing

Contributions are welcome! Please submit pull requests or open issues for bugs and feature requests.

## Contact

For questions or support, please open an issue on GitHub.
