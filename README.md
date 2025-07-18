# hotcurves.fun & $HOTKEY Technical Overview

## Overview

**Hotkey** is a trustless trading hub enabling seamless dTAO swaps, subnet token trading, and omnichain token launches, built securely on EVM-native infrastructure.

**$HOTKEY** is the native utility and governance token for **hotcurves.fun**, an innovative launchpad utilizing Uniswap V4 Hooks to deliver a secure, fair, and automated trading environment for new token launches.

Leveraging Uniswap V4 pools, **hotcurves.fun** enhances security, mitigates frontrunning risks, and incorporates automated liquidity management, ensuring fair price discovery and sustainable liquidity.

---

## ⚙️ Key Technical Features

### 1. Smart Liquidity Pools (HOTKEY-Paired)
- Every token launched on hotcurves.fun is paired directly with **$HOTKEY**, boosting token demand and liquidity.
- Pools are automatically created with Uniswap V4 Hooks, enforcing trading rules and preventing unauthorized liquidity additions.
- Liquidity pools are permanently locked within hotcurves contracts, providing stability and preventing rug pulls.

### 2. Frontrunning & MEV Protection
- Integrates TWAP-based pricing via Uniswap V3 Oracle Data to prevent MEV attacks and price manipulation.
- Pools feature custom tick spacing and advanced security to protect against slippage and price exploits.

---

## 🛠 Technical Components

### Uniswap V4 Hook Implementation
- Enforces security on pools, automates liquidity management, and prevents unauthorized trading behaviors.
- Restricts liquidity additions to approved trading pairs, ensuring compliance.

### Dynamic TWAP Calculation for Secure Pricing
- Uses Uniswap V3 historical observations for accurate TWAP-based pricing.
- Prevents price manipulation by bots or malicious MEV strategies.

---

## 🔒 Security & Audit Considerations

### Prevention of Unauthorized Liquidity Pools
- Custom transfer restrictions prevent liquidity additions to unauthorized pools.
- Only authorized HOTKEY/token pairs follow defined fee structures.

### Liquidity Permanence & Protection
- Liquidity in hotcurves pools is permanently locked, ensuring stability.
- No developer or project owner can remove liquidity, eliminating rug-pull risks.

### Optimized Contract Efficiency
- Redundant safety checks optimized for maximum gas efficiency.
- Adheres strictly to CEI (Checks-Effects-Interactions) pattern to avoid reentrancy attacks.

---

## 📦 hotcurves.fun Deploy Smart Contracts
**Base**

| Contract         | Key              | Value                                      |
|------------------|------------------|--------------------------------------------|
| HotCurvesFactory | poolManager      | 0x498581fF718922c3f8e6A244956aF099B2652b2b   |
| HotCurvesInfo    | hotKey           | 0x374Ad0440Cd5c8E1A8412C156BeeEcE108EF4bB6   |
| HotCurvesInfo    | stateview        | 0xA3c0c9b65baD0b08107Aa264b0f3dB444b867A71   |
| HotCurves        | hotKey           | 0x374Ad0440Cd5c8E1A8412C156BeeEcE108EF4bB6   |
| HotCurves        | weth             | 0x4200000000000000000000000000000000000006   |
| HotCurves        | IPositionManager | 0x7C5f5A4bBd8fD63184577525326123B519429bDc   |
| HotCurves        | router           | 0x2626664c2603336E57B271c5C0b26F421741e481   |
| HotCurves        | factoryV3        | 0x33128a8fC17869897dcE68Ed026d694621f6FDfD   |
| HotCurves        | quoter           | 0x0d5e0F971ED27FBfF6c2837bf31316121532048D   |

**Arbitrum**

| Contract         | Key              | Value                                      |
|------------------|------------------|--------------------------------------------|
| HotCurvesFactory | poolManager      | 0x360E68faCcca8cA495c1B759Fd9EEe466db9FB32   |
| HotCurvesInfo    | hotKey           | 0x374Ad0440Cd5c8E1A8412C156BeeEcE108EF4bB6   |
| HotCurvesInfo    | stateview        | 0x76Fd297e2D437cd7f76d50F01AfE6160f86e9990   |
| HotCurves        | hotKey           | 0x374Ad0440Cd5c8E1A8412C156BeeEcE108EF4bB6   |
| HotCurves        | weth             | 0x82aF49447D8a07e3bd95BD0d56f35241523fBab1   |
| HotCurves        | IPositionManager | 0xd88F38F930b7952f2DB2432Cb002E7abbF3dD869   |
| HotCurves        | router           | 0x68b3465833fb72A70ecDF485E0e4C7bD8665Fc45   |
| HotCurves        | factoryV3        | 0x1F98431c8aD98523631AE4a59f267346ea31F984   |
| HotCurves        | quoter           | 0x3972C00f7ed4885e145823eb7C655375d275A1C5   |

**Ethereum**

| Contract         | Key              | Value                                      |
|------------------|------------------|--------------------------------------------|
| HotCurvesFactory | poolManager      | 0x000000000004444c5dc75cB358380D2e3dE08A90   |
| HotCurvesInfo    | hotKey           | 0x018DD3A0Dd7F213cc822076b3800816d3CE1ED86   |
| HotCurvesInfo    | stateview        | 0x7fFE42C4a5DEeA5b0feC41C94C136Cf115597227   |
| HotCurves        | hotKey           | 0x018DD3A0Dd7F213cc822076b3800816d3CE1ED86   |
| HotCurves        | weth             | 0xC02aaA39b223FE8D0A0e5C4F27eAD9083C756Cc2   |
| HotCurves        | IPositionManager | 0xbD216513d74C8cf14cf4747E6AaA6420FF64ee9e   |
| HotCurves        | router           | 0x68b3465833fb72A70ecDF485E0e4C7bD8665Fc45   |
| HotCurves        | factoryV3        | 0x1F98431c8aD98523631AE4a59f267346ea31F984   |
| HotCurves        | quoter           | 0x52F0E24D1c21C8A0cB1e5a5dD6198556BD9E1203   |

**BSC**

| Contract         | Key              | Value                                      |
|------------------|------------------|--------------------------------------------|
| HotCurvesFactory | poolManager      | 0x28e2Ea090877bF75740558f6BFB36A5ffeE9e9dF   |
| HotCurvesInfo    | hotKey           | 0x374Ad0440Cd5c8E1A8412C156BeeEcE108EF4bB6   |
| HotCurvesInfo    | stateview        | 0xd13Dd3D6E93f276FAfc9Db9E6BB47C1180aeE0c4   |
| HotCurves        | hotKey           | 0x374Ad0440Cd5c8E1A8412C156BeeEcE108EF4bB6   |
| HotCurves        | weth             | 0xbb4CdB9CBd36B01bD1cBaEBF2De08d9173bc095c   |
| HotCurves        | IPositionManager | 0x7A4a5c919aE2541AeD11041A1AEeE68f1287f95b   |
| HotCurves        | router           | 0xB971eF87ede563556b2ED4b1C0b0019111Dd85d2   |
| HotCurves        | factoryV3        | 0xdB1d10011AD0Ff90774D0C6Bb92e5C5c8b4461F7   |
| HotCurves        | quoter           | 0x9F75dD27D6664c475B90e105573E550ff69437B0   |

---

## 🌐 Deployment Parameters

**Ethereum, Base, Arbitrum**

- **Fee:** `0.0012 ETH`  
  ```
  1200000000000000
  ```

- **Featured Amounts:** `[0, 0.12 ETH, 0.18 ETH, 0.24 ETH]`  
  ```
  [0,120000000000000000,180000000000000000,240000000000000000]
  ```

- **Virtual ETH LP:** `0.78 ETH`  
  ```
  780000000000000000
  ```

- **MC:** `11.5 ETH`  
  ```
  11500000000000000000
  ```

**Binance Smart Chain (BSC)**

- **Fee:** `0.05 BNB`  
  ```
  50000000000000000
  ```

- **Featured Amounts:** `[0, 0.5 BNB, 0.75 BNB, 1 BNB]`  
  ```
  [0,500000000000000000,750000000000000000,1000000000000000000]
  ```

- **Virtual ETH LP:** `3.54 BNB`  
  ```
  3540000000000000000
  ```

- **MC:** `51.9 BNB`  
  ```
  51900000000000000000
  ```

---

## 📦 hotcurves.fun Deploy Smart Contracts
**Deploy SwapHelper**
```
forge create --rpc-url base --private-key <PRIVATE_KEY> src/lib/SwapHelper.sol:SwapHelper --broadcast
```

**Deploy hotcurves on Ethereum, Base, Arbitrum**
```
forge script --rpc-url base script/DeployContracts.s.sol --broadcast
```

**Deploy hotcurves on Binance Smart Chain**
```
forge script --rpc-url bsc script/DeployBSCContracts.s.sol --broadcast
```

---

## 📌 Deployed Contract Addresses (Ethereum, Base, Arbitrum, BSC)

| Contract      | Address                                      |
|---------------|----------------------------------------------|
| **SwapHelper**   | `0xDB32a04AA9D177D335874A2851b0cEC5631775a5` |
| **Factory**   | `0xf09a5693CDeddc59Dd2916633150B6E4A577E2D3` |
| **HotcurveInfo** | `0x3BE0De225e1Cd3559E34d8909FF42C95F233D8ed` |
| **Multicall** | `0x6922c82379EC6b4F86061551B552B02C1063D8D5` |

---

## 🔗 Official Resources

- **Website:** [hotcurves.fun](https://hotcurves.fun)
