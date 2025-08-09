module MyModule::SimpleToken {
    use aptos_framework::signer;
    use aptos_framework::coin::{Self, Coin, MintCapability, BurnCapability};
    use std::string;
    use std::option;

    /// Token struct - represents our custom token
    struct SimpleToken has key {}

    /// Resource to store mint and burn capabilities
    struct TokenCapabilities has key {
        mint_cap: MintCapability<SimpleToken>,
        burn_cap: BurnCapability<SimpleToken>,
    }

    /// Error codes
    const E_NOT_OWNER: u64 = 1;
    const E_INSUFFICIENT_BALANCE: u64 = 2;

    /// Initialize the token - this should be called once by the module publisher
    public fun initialize_token(account: &signer) {
        let account_addr = signer::address_of(account);
        
        // Initialize the coin with token info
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

        // Destroy freeze capability as we don't need it
        coin::destroy_freeze_cap(freeze_cap);
    }

    /// Function 1: Mint tokens to a specific address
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

    /// Function 2: Burn tokens from sender's account
    public fun burn_tokens(account: &signer, amount: u64) acquires TokenCapabilities {
        // Find the owner who has the burn capability
        let account_addr = signer::address_of(account);
        
        // For simplicity, assuming the module publisher is the only one who can burn
        // In a real scenario, you might want to implement different burn mechanics
        let coins = coin::withdraw<SimpleToken>(account, amount);
        
        // Get burn capability from the token creator (you'll need to pass creator address)
        // This is a simplified version - in practice you'd need better access control
        coin::burn<SimpleToken>(coins, &borrow_global<TokenCapabilities>(@MyModule).burn_cap);
    }
}