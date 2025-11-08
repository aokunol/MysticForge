# MysticForge Codex

## 🔮 Overview

MysticForge Codex is an innovative blockchain-based platform where mages compete to master ancient spells by discovering the correct magical formulas. Built on the Stacks blockchain using Clarity smart contracts, this decentralized application creates a unique gaming experience where knowledge, timing, and mystical prowess determine success.

## ✨ Core Mechanics

### The Spellcasting Journey

1. **Spell Inscription**: An Archmage inscribes a new spell manuscript with a hidden formula
2. **Spell Casting**: Aspiring mages attempt to cast the spell by submitting their formula interpretations
3. **Spell Sealing**: When the timeframe expires, the spell is sealed and no more attempts are accepted
4. **Formula Verification**: The correct formulas are verified against the master spell
5. **Essence Distribution**: Successful mages withdraw their earned mystical essence (STX)

## 🎯 Key Features

- **Decentralized Spell Academy**: Fully on-chain spell management system
- **Mage Chronicles**: Track your personal journey through attempted and mastered spells
- **Essence Vault**: Automated reward distribution for successful mages
- **Mastery Sequences**: Build impressive winning streaks
- **Emergency Controls**: Archmage oversight for exceptional circumstances

## 🏗️ Smart Contract Architecture

### State Variables
- `next-spell-id`: Tracks the latest spell manuscript number
- `academy-offering`: Required STX offering to inscribe or cast spells (default: 1 STX)
- `academy-vault`: Total STX held in the academy contract

### Data Maps
- **spell-manuscripts**: Complete spell information and metadata
- **mage-formulas**: Individual mage attempts and results
- **spell-masters**: Successful mages per spell
- **mage-chronicles**: Lifetime statistics for each mage

## 📜 Main Functions

### For Spell Crafters
```clarity
(inscribe-spell 
  (spell-incantation (string-ascii 200)) 
  (correct-formula (string-ascii 100)) 
  (timeframe-blocks uint))
```
Create a new spell challenge with your chosen incantation and secret formula.

### For Aspiring Mages
```clarity
(cast-spell 
  (spell-id uint) 
  (attempted-formula (string-ascii 100)))
```
Submit your interpretation of the spell formula to earn essence.

```clarity
(withdraw-essence (spell-id uint))
```
Claim your earned essence after successfully mastering a spell.

### Administrative Functions
```clarity
(seal-spell (spell-id uint))
(finalize-spell (spell-id uint))
(verify-formula (spell-id uint) (mage principal))
```

## 🔐 Security Features

- Principal-based authentication for all transactions
- Block height validation for spell timeframes
- Double-attempt prevention
- Essence claim verification
- Archmage-only emergency controls

## 💎 Tokenomics

- **Academy Offering**: 1 STX (configurable by Archmage)
- **Essence Distribution**: 50% of total vault distributed among successful mages
- **Remaining Vault**: Stays in academy for future operations

## 🚀 Getting Started

### Prerequisites
- Stacks wallet (Hiro Wallet, Xverse, etc.)
- STX tokens for spell offerings
- Clarity CLI for contract deployment (optional)

### Deployment
```bash
clarinet contract deploy mysticforge-codex
```

### Interaction
```clarity
;; Inscribe your first spell
(contract-call? .mysticforge-codex inscribe-spell 
  "Ancient spell of fire summoning" 
  "IGNIS-MAXIMUS" 
  u1000)

;; Cast a spell
(contract-call? .mysticforge-codex cast-spell 
  u1 
  "IGNIS-MAXIMUS")
```

## 📊 Read-Only Functions

Query spell and mage information without transactions:
- `get-spell-manuscript`
- `get-spell-info`
- `get-mage-formula`
- `get-mage-chronicle`
- `is-spell-active`
- `can-withdraw-essence`

## 🎮 Game Strategy

1. **Study the Incantation**: Carefully read spell descriptions
2. **Time Your Casting**: Submit formulas before the terminus block
3. **Build Sequences**: Maintain mastery streaks for prestige
4. **Withdraw Wisely**: Claim essence after spell finalization

## 🛡️ Error Codes

| Code | Description |
|------|-------------|
| u100 | Archmage-only function |
| u101 | Spell not found |
| u102 | Already attempted this spell |
| u103 | Spell sealed (expired) |
| u104 | Insufficient mana (STX) |
| u105 | Spell not sealed yet |
| u400-u407 | Various validation errors |

## 🌟 Mage Statistics

Track your academy performance:
- **Spells Attempted**: Total spells you've cast
- **Spells Mastered**: Successfully cast spells
- **Total Essence**: Lifetime STX earnings
- **Current Sequence**: Active winning streak
- **Peak Sequence**: Best historical streak


## 🤝 Contributing

Contributions are welcome! Please follow these guidelines:
1. Fork the repository
2. Create a feature branch
3. Test thoroughly with Clarinet
4. Submit a pull request

## 📞 Support

For questions and support:
- GitHub Issues: [Report bugs or request features]
- Discord: [Join our mage community]
- Documentation: [Full API reference]

## 🔮 Future Enhancements

- Multi-spell tournaments
- Mage guilds and teams
- Rare spell NFTs
- Cross-chain spell bridges
- Advanced mastery rankings

---
