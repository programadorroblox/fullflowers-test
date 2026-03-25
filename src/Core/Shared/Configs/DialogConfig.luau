return {
    -- NPC Vendedor de Móveis
    Merchant = {
        EMPTY = {
            "Hey there! Looking to make some coins?",
            "Find some furniture to sell and bring it to me!",
        },
        DIRTY = {
            "Whoa, that's filthy!",
            "Clean that up first, then we can talk business.",
        },
        OFFER = {
            "I'll give you %d coins for this piece.",
            "Looks good! I can offer you %d coins for it.",
        },
        SOLD = {
            "Thanks for the business! You now have %d coins.",
            "Pleasure doing business! Your total: %d coins.",
        },
        FAIL = {
            "Oh, something doesn't look right with that item.",
            "Sorry, try again!",
        },
    },
    
    Collector = {
        EMPTY = {
            "Greetings! I'm seeking rare furniture pieces.",
            "If you find any antiques, I'll pay top dollar!",
        },
        DIRTY = {
            "My word! That needs restoration first!",
            "A true collector never accepts dirty items. Clean it!",
        },
        OFFER = {
            "Magnificent! I'll pay %d coins for this treasure.",
            "A fine piece! %d coins is my offer.",
        },
        SOLD = {
            "Splendid transaction! Your collection: %d coins.",
            "Excellent! You now possess %d coins in total.",
        },
        FAIL = {
            "Hmm, this doesn't meet my standards.",
            "Not quite what I'm looking for, I'm afraid.",
        },
    },
}