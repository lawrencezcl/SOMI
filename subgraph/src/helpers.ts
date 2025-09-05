import { Address, BigDecimal, BigInt } from '@graphprotocol/graph-ts'
import { ERC20 } from '../generated/SomniFactory/ERC20'

export function fetchTokenSymbol(tokenAddress: Address): string {
  let contract = ERC20.bind(tokenAddress)
  let symbolResult = contract.try_symbol()
  
  if (symbolResult.reverted) {
    return 'UNKNOWN'
  }
  
  return symbolResult.value
}

export function fetchTokenName(tokenAddress: Address): string {
  let contract = ERC20.bind(tokenAddress)
  let nameResult = contract.try_name()
  
  if (nameResult.reverted) {
    return 'Unknown Token'
  }
  
  return nameResult.value
}

export function fetchTokenDecimals(tokenAddress: Address): BigInt {
  let contract = ERC20.bind(tokenAddress)
  let decimalsResult = contract.try_decimals()
  
  if (decimalsResult.reverted) {
    return BigInt.fromI32(18)
  }
  
  return BigInt.fromI32(decimalsResult.value)
}

export function fetchTokenTotalSupply(tokenAddress: Address): BigInt {
  let contract = ERC20.bind(tokenAddress)
  let totalSupplyResult = contract.try_totalSupply()
  
  if (totalSupplyResult.reverted) {
    return BigInt.fromI32(0)
  }
  
  return totalSupplyResult.value
}

export function convertTokenToDecimal(tokenAmount: BigInt, exchangeDecimals: BigInt): BigDecimal {
  if (exchangeDecimals == BigInt.fromI32(0)) {
    return tokenAmount.toBigDecimal()
  }
  
  return tokenAmount.toBigDecimal().div(exponentToBigDecimal(exchangeDecimals))
}

export function exponentToBigDecimal(decimals: BigInt): BigDecimal {
  let bd = BigDecimal.fromString('1')
  for (let i = BigInt.fromI32(0); i.lt(decimals); i = i.plus(BigInt.fromI32(1))) {
    bd = bd.times(BigDecimal.fromString('10'))
  }
  return bd
}

// Price calculations would need actual price oracles in production
export function getETHPriceInUSD(): BigDecimal {
  // Mock ETH price - in production, use a price oracle
  return BigDecimal.fromString('2000')
}

export function findETHPerToken(token: Address): BigDecimal {
  // Mock token price calculation - in production, calculate from pool reserves
  return BigDecimal.fromString('1')
}

export function getTrackedVolumeUSD(
  tokenAmount0: BigDecimal,
  token0: Address,
  tokenAmount1: BigDecimal,
  token1: Address
): BigDecimal {
  // Mock volume calculation - in production, use proper price tracking
  return tokenAmount0.plus(tokenAmount1)
}

export function getTrackedLiquidityUSD(
  reserve0: BigDecimal,
  token0: Address,
  reserve1: BigDecimal,
  token1: Address
): BigDecimal {
  // Mock liquidity calculation - in production, use proper price tracking
  return reserve0.plus(reserve1)
}