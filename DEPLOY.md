# Deploy Record — TavernLedger on Gno.land Onyx (onyx-1)

- **Status**: ✅ DEPLOYED & VERIFIED on-chain
- **Date**: 29 Nov 2026
- **Realm pkgpath**: `gno.land/r/g1g6ysw0rths6kdyaxyf8er9pk3ltms3fkfqda4s/tavernledger`
  (personal namespace — generic `gno.land/r/tavernledger` is reserved; personal realms deploy under the deployer's address)
- **Deployer**: g1g6ysw0rths6kdyaxyf8er9pk3ltms3fkfqda4s
- **TX hash**: `kKgw1AlnNnILzkvjEF6VJowTb3jabh1lb3lNUKCyHb8=`
- **Height**: 1502887 · gas used 17,317,990 / 50,000,000
- **Chain**: onyx-1 · RPC https://rpc.onyx.testnets.gno.land:443
- **Files on-chain**: gnomod.toml, tavernledger.gno, tavernledger_test.gno

## Verification
```
gnokey query vm/qfile \
  -data "gno.land/r/g1g6ysw0rths6kdyaxyf8er9pk3ltms3fkfqda4s/tavernledger" \
  -remote https://rpc.onyx.testnets.gno.land:443
# → gnomod.toml / tavernledger.gno / tavernledger_test.gno
```

## Interact
```
gnokey maketx call \
  -pkgpath "gno.land/r/g1g6ysw0rths6kdyaxyf8er9pk3ltms3fkfqda4s/tavernledger" \
  -func "Register" -args '"nickname"' \
  -gas-fee 2000000ugnot -gas-wanted 2000000 \
  -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443 <yourkey> --broadcast
```
