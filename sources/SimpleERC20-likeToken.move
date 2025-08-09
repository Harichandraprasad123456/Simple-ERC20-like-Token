module MyModule::SimpleToken {
    use aptos_framework::signer;
    use aptos_framework::coin::{Self, Coin, MintCapability, BurnCapability};
    use std::string;
    use std::option;

    
    struct SimpleToken has key {}

    
    struct TokenCapabilities has key {
        mint_cap: MintCapability<SimpleToken>,
        burn_cap: BurnCapability<SimpleToken>,
    }


    const E_NOT_OWNER: u64 = 1;
    const E_INSUFFICIENT_BALANCE: u64 = 2;

    public fun initialize_token(account: &signer) {
        let account_addr = signer::address_of(account);
        
        
        let (burn_cap, freeze_cap, mint_cap) = coin::initialize<SimpleToken>(
            account,
            string::utf8(b"Simple Token"),
            string::utf8(b"SIM"),
            8, // decimals
            false, // monitor_supply
        );

        // Store capabilities
        move_to(account, TokenCapabilities {
            mint_cap,
            burn_cap,
        });

        
        coin::destroy_freeze_cap(freeze_cap);
    }

  
    public fun mint_tokens(
        owner: &signer, 
        to_address: address, 
        amount: u64
    ) acquires TokenCapabilities {
        let owner_addr = signer::address_of(owner);
        assert!(exists<TokenCapabilities>(owner_addr), E_NOT_OWNER);
        
        let caps = borrow_global<TokenCapabilities>(owner_addr);
        let coins = coin::mint<SimpleToken>(amount, &caps.mint_cap);
        coin::deposit<SimpleToken>(to_address, coins);
    }

   
    public fun burn_tokens(account: &signer, amount: u64) acquires TokenCapabilities {
        
        let account_addr = signer::address_of(account);
        
        
        let coins = coin::withdraw<SimpleToken>(account, amount);
        
        coin::burn<SimpleToken>(coins, &borrow_global<TokenCapabilities>(@MyModule).burn_cap);
    }

}
