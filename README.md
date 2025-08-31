# 🎭 NFT-Based Casting Access

A revolutionary smart contract system that enables verified talent to access exclusive casting opportunities through NFT-based actor resumes.

## 🌟 Overview

This Clarity smart contract creates a decentralized casting platform where:
- 🎪 Talent mints NFT "actor resumes" with their credentials
- ✅ Contract owners can verify talent authenticity
- 🎬 Casting directors create roles with specific requirements
- 🔐 Only qualified, verified talent can audition for premium roles

## ✨ Key Features

- **🎭 Talent NFTs**: Unique digital actor resumes stored on-chain
- **🛡️ Verification System**: Official talent verification by authorized parties
- **🎯 Role Management**: Casting directors create and manage audition opportunities
- **📋 Smart Applications**: Automated eligibility checking for role applications
- **⏰ Deadline Management**: Time-bound audition periods
- **🔄 Transfer Support**: NFT ownership transfers with profile updates

## 🚀 Usage Instructions

### For Talent (Actors/Performers)

#### 1. Mint Your Talent NFT 🎪
```clarity
(contract-call? .NFT-Based-Casting-Access mint-talent-nft "John Doe" u5)
```
- Creates your digital actor resume
- `name`: Your professional name (max 50 characters)
- `experience-years`: Years of acting experience

#### 2. Update Your Profile 📝
```clarity
(contract-call? .NFT-Based-Casting-Access update-talent-profile u1 "Jane Smith" u8)
```

#### 3. Apply for Roles 🎬
```clarity
(contract-call? .NFT-Based-Casting-Access apply-for-role u1 u1)
```
- Must own the talent NFT
- Must meet role requirements (experience, verification)

### For Casting Directors 🎬

#### 1. Create Casting Roles 📢
```clarity
(contract-call? .NFT-Based-Casting-Access create-casting-role 
    "Lead Actor - Romeo" 
    "Seeking experienced actor for Romeo in modern adaptation" 
    u3 
    true 
    u1000)
```
Parameters:
- `title`: Role title (max 100 characters)
- `description`: Role details (max 500 characters)
- `min-experience`: Minimum years of experience required
- `requires-verification`: Whether talent must be verified
- `audition-deadline`: Block height deadline for applications

#### 2. Review Applications 📋
```clarity
(contract-call? .NFT-Based-Casting-Access update-application-status u1 u1 "accepted")
```

#### 3. Deactivate Roles 🔒
```clarity
(contract-call? .NFT-Based-Casting-Access deactivate-role u1)
```

### For Contract Owners 👑

#### Verify Talent ✅
```clarity
(contract-call? .NFT-Based-Casting-Access verify-talent u1 "Acting School Graduate")
```

#### Batch Verify Multiple Talents 🔄
```clarity
(contract-call? .NFT-Based-Casting-Access batch-verify-talents (list u1 u2 u3) "Industry Professional")
```

## 🔍 Read-Only Functions

### Check Talent Information 👤
```clarity
(contract-call? .NFT-Based-Casting-Access get-talent-profile u1)
(contract-call? .NFT-Based-Casting-Access is-talent-verified u1)
```

### Check Role Details 🎭
```clarity
(contract-call? .NFT-Based-Casting-Access get-casting-role u1)
(contract-call? .NFT-Based-Casting-Access can-apply-for-role u1 u1)
```

### Check Application Status 📊
```clarity
(contract-call? .NFT-Based-Casting-Access get-application-status u1 u1)
```

## 🏗️ Contract Architecture

- **Talent NFTs**: ERC-721 style tokens representing actor credentials
- **Profile Management**: On-chain storage of talent information
- **Role Creation**: Casting directors define audition requirements
- **Access Control**: Smart verification and experience requirements
- **Application Tracking**: Complete audition application lifecycle

## 🛡️ Security Features

- ✅ Owner-only verification privileges
- ✅ NFT ownership validation for applications
- ✅ Role creator permissions for application management
- ✅ Time-based deadline enforcement
- ✅ Experience and verification requirements

## 🔧 Development Setup

1. **Install Clarinet** 📦
```bash
npm install -g @hirosystems/clarinet-cli
```

2. **Run Tests** 🧪
```bash
clarinet test
```

3. **Check Contract** ✅
```bash
clarinet check
```

4. **Deploy Locally** 🏠
```bash
clarinet integrate
```

## 📈 Use Cases

- **🎪 Theater Productions**: Verify actors for professional theater roles
- **🎬 Film Casting**: Screen talent for movie productions with experience requirements
- **📺 TV Shows**: Manage ongoing casting for series with verified talent pools
- **🎵 Music Videos**: Quick casting for performers with specific skill sets
- **🎯 Commercial Casting**: Efficient talent matching for advertising campaigns

## 🎯 Future Enhancements

- 📊 Talent reputation scoring
- 🤝 Multi-signature role approvals
- 💰 Staking mechanisms for applications
- 🏆 Achievement badges and certifications
- 📱 Integration with talent agencies

---

*Built with ❤️ on Stacks blockchain*
