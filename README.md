# AgriChainAI

A complete Flutter dApp for tokenizing African farmers' crops as NFTs, with AI predictions and blockchain marketplace.

## Features
- JWT-based authentication (Node.js + MongoDB)
- Crop tokenization as ERC-721 NFTs
- AI yield predictions
- Wallet integration (MetaMask/Frighther)
- IPFS storage for metadata
- Farmer, Investor, and Admin dashboards

## Setup

### Backend
1. `cd backend`
2. `npm install`
3. Set up `.env` with MongoDB URI and JWT secret
4. `npm start`

### Smart Contract
1. Deploy `AgriChainToken.sol` to Polygon/Celo testnet using Hardhat

### Flutter
1. `flutter pub get`
2. Update API URLs in `api_service.dart`
3. `flutter run`

## Deployment
- Backend: Vercel
- Smart Contract: Hardhat deploy
- Flutter: Build APK/iOS

## Tech Stack
- Frontend: Flutter + Riverpod
- Backend: Node.js + Express + MongoDB
- Blockchain: Solidity + Web3Dart
- AI: TensorFlow Lite / OpenAI API
- Storage: IPFS via web3.storage
