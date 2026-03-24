return {
	["CURRENCY_ADDED"] = function(replica, action: { Amount: number })
		assert(typeof(action.Amount) == "number", "Amount must be a number")
		assert(action.Amount > 0, "Amount must be greater than 0")

		local amount = action.Amount
		local currentAmount = replica.Data.Coins or 0

		replica:Set({ "Coins" }, currentAmount + amount)
	end,
}
