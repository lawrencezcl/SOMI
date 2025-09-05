import { PairCreated } from '../generated/SomniFactory/SomniFactory'
import { SomniPair as PairTemplate } from '../generated/templates'
import { Factory, Pool, Token } from '../generated/schema'
import { Address, BigDecimal, BigInt, Bytes } from '@graphprotocol/graph-ts'
import { fetchTokenDecimals, fetchTokenName, fetchTokenSymbol } from './helpers'

export function handlePairCreated(event: PairCreated): void {
  // Load or create factory
  let factory = Factory.load(event.address)
  if (factory === null) {
    factory = new Factory(event.address)
    factory.totalPairs = BigInt.fromI32(0)
    factory.totalVolume = BigDecimal.fromString('0')
    factory.totalVolumeUSD = BigDecimal.fromString('0')
    factory.totalLiquidity = BigDecimal.fromString('0')
    factory.totalLiquidityUSD = BigDecimal.fromString('0')
    factory.totalFees = BigDecimal.fromString('0')
    factory.totalFeesUSD = BigDecimal.fromString('0')
    factory.pairCount = BigInt.fromI32(0)
    factory.txCount = BigInt.fromI32(0)
  }

  // Load or create token0
  let token0 = Token.load(event.params.token0)
  if (token0 === null) {
    token0 = new Token(event.params.token0)
    token0.symbol = fetchTokenSymbol(event.params.token0)
    token0.name = fetchTokenName(event.params.token0)
    token0.decimals = fetchTokenDecimals(event.params.token0)
    token0.totalSupply = BigInt.fromI32(0)
    token0.tradeVolume = BigDecimal.fromString('0')
    token0.tradeVolumeUSD = BigDecimal.fromString('0')
    token0.txCount = BigInt.fromI32(0)
    token0.derivedETH = BigDecimal.fromString('0')
    token0.derivedUSD = BigDecimal.fromString('0')
    token0.save()
  }

  // Load or create token1
  let token1 = Token.load(event.params.token1)
  if (token1 === null) {
    token1 = new Token(event.params.token1)
    token1.symbol = fetchTokenSymbol(event.params.token1)
    token1.name = fetchTokenName(event.params.token1)
    token1.decimals = fetchTokenDecimals(event.params.token1)
    token1.totalSupply = BigInt.fromI32(0)
    token1.tradeVolume = BigDecimal.fromString('0')
    token1.tradeVolumeUSD = BigDecimal.fromString('0')
    token1.txCount = BigInt.fromI32(0)
    token1.derivedETH = BigDecimal.fromString('0')
    token1.derivedUSD = BigDecimal.fromString('0')
    token1.save()
  }

  // Create pool
  let pool = new Pool(event.params.pair)
  pool.token0 = token0.id
  pool.token1 = token1.id
  pool.isStable = event.params.isStable
  pool.fee = event.params.fee
  pool.amplification = event.params.amplification
  pool.factory = factory.id
  pool.reserve0 = BigDecimal.fromString('0')
  pool.reserve1 = BigDecimal.fromString('0')
  pool.totalSupply = BigDecimal.fromString('0')
  pool.reserveETH = BigDecimal.fromString('0')
  pool.reserveUSD = BigDecimal.fromString('0')
  pool.trackedReserveETH = BigDecimal.fromString('0')
  pool.token0Price = BigDecimal.fromString('0')
  pool.token1Price = BigDecimal.fromString('0')
  pool.volumeToken0 = BigDecimal.fromString('0')
  pool.volumeToken1 = BigDecimal.fromString('0')
  pool.volumeUSD = BigDecimal.fromString('0')
  pool.untrackedVolumeUSD = BigDecimal.fromString('0')
  pool.txCount = BigInt.fromI32(0)
  pool.liquidityProviderCount = BigInt.fromI32(0)
  pool.createdAtTimestamp = event.block.timestamp
  pool.createdAtBlockNumber = event.block.number
  pool.tokens = [token0.id, token1.id]
  pool.save()

  // Update factory
  factory.pairCount = factory.pairCount.plus(BigInt.fromI32(1))
  factory.totalPairs = factory.totalPairs.plus(BigInt.fromI32(1))
  factory.save()

  // Create template to track pair events
  PairTemplate.create(event.params.pair)
}