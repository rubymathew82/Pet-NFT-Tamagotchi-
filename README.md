# 🐾 Pet NFT Tamagotchi

Keep your digital pet alive through daily interactions! 🎮✨

## 📖 Overview

Pet NFT Tamagotchi is a blockchain-based virtual pet game built on Stacks. Each pet is a unique NFT that requires daily care to survive and thrive. Watch your pet evolve from an egg 🥚 to a baby 👶 to an adult 🦄, but be careful - neglect them for too long and they might die! 💀

## 🎯 Features

- **🏠 Mint Pets**: Create your unique digital companion
- **🍎 Feed Daily**: Keep your pet's hunger satisfied
- **🎾 Play Together**: Boost your pet's happiness through play
- **📈 Evolution System**: Watch pets grow through different life stages
- **⏰ Daily Interaction Limits**: Realistic care requirements
- **💔 Life & Death**: Pets die without proper care
- **🔄 Transfer System**: Trade living pets with others

## 🎮 How to Play

### 1. Mint Your Pet 🐣
```clarity
(contract-call? .pet-nft-tamagotchi mint-pet "Fluffy")
```

### 2. Feed Your Pet 🍖
```clarity
(contract-call? .pet-nft-tamagotchi feed-pet u1)
```

### 3. Play with Your Pet 🎈
```clarity
(contract-call? .pet-nft-tamagotchi play-with-pet u1)
```

### 4. Check Pet Status 📊
```clarity
(contract-call? .pet-nft-tamagotchi get-pet-status u1)
```

## 🔄 Pet Life Cycle

| Stage | Description | Duration | Abilities |
|-------|-------------|----------|-----------|
| 🥚 **Egg** | Just born, can only be fed | 1 day | Feed only |
| 👶 **Baby** | Young and playful | 2 days | Feed + Play |
| 🦄 **Adult** | Fully grown companion | Forever | Feed + Play |
| 💀 **Dead** | Neglected for too long | Permanent | None |

## ⚠️ Game Rules

- 🕐 **Daily Interactions**: Feed and play once per day maximum
- ⏳ **Survival Limit**: Pets die after 3 days without any interaction
- 🚫 **No Resurrection**: Dead pets cannot be revived (except by admin)
- 🎯 **Stats Cap**: Happiness and hunger max out at 100
- 🔒 **Owner Only**: Only pet owners can interact with their pets

## 🛠️ Development

### Setup
```bash
clarinet new pet-tamagotchi-project
cd pet-tamagotchi-project
```

### Testing
```bash
clarinet test
```

### Deploy
```bash
clarinet deploy
```

## 📋 Contract Functions

### Public Functions
- `mint-pet(name)` - Create a new pet NFT
- `feed-pet(token-id)` - Feed your pet to reduce hunger
- `play-with-pet(token-id)` - Play to increase happiness
- `transfer(token-id, sender, recipient)` - Transfer pet ownership

### Read-Only Functions
- `get-pet-status(token-id)` - Get complete pet information
- `get-pet-data(token-id)` - Get raw pet data
- `is-pet-alive(token-id)` - Check if pet is still alive
- `calculate-pet-state(token-id)` - Get current pet life stage

## 🎓 Learning Objectives

This contract demonstrates:
- **State Management**: Complex pet state tracking and evolution
- **Time-based Logic**: Daily interaction limits and aging
- **NFT Implementation**: Standard NFT with custom metadata
- **Access Control**: Owner-only functions and permissions
- **Data Structures**: Maps for pet data and daily statistics

## 🚀 Future Enhancements

- 🏆 Breeding system for creating new pets
- 🎁 Special items and accessories
- 🏅 Achievement system and rewards
- 👥 Social features and pet battles
- 📱 Web interface for easier interaction

---

**Remember**: Your pet depends on you! 💝 Don't let them down! 🐾
```

**Git Commit Message:**
```
feat: implement Pet NFT Tamagotchi with daily care mechanics
```

**GitHub Pull Request Title:**
```
🐾 Add Pet NFT Tamagotchi - Interactive Virtual Pet Game
```

**GitHub Pull Request Description:**
```
## 🎮

