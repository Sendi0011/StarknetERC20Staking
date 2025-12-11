#[starknet::contract]
pub mod ERC20Staking {
    use starknet::ContractAddress;
    use starknet::get_caller_address;
    use openzeppelin::token::erc20::interface::IERC20DispatcherTrait;
    use openzeppelin::token::erc20::interface::IERC20Dispatcher;

    #[storage]
    struct Storage {
        token: ContractAddress,
        total_staked: u256,
        balances: LegacyMap<ContractAddress, u256>,
    }

    #[event]
    enum Event {
        Staked { user: ContractAddress, amount: u256 },
        Withdrawn { user: ContractAddress, amount: u256 },
    }

    #[constructor]
    fn constructor(ref self: Storage, token: ContractAddress) {
        self.token.write(token);
    }

    // =========================
    // STAKE
    // =========================
    #[external(v0)]
    fn stake(ref self: Storage, amount: u256) {
        assert(amount > 0, 'Stake: amount must be > 0');

        let caller = get_caller_address();
        let token = self.token.read();

        let erc20 = IERC20Dispatcher { contract_address: token };

        // Transfer tokens from user → staking contract
        erc20.transfer_from(caller, starknet::contract_address_const::<0x1>(), amount);

        let prev_balance = self.balances.read(caller);
        self.balances.write(caller, prev_balance + amount);

        let prev_total = self.total_staked.read();
        self.total_staked.write(prev_total + amount);

        self.emit(Event::Staked { user: caller, amount });
    }

    // =========================
    // WITHDRAW
    // =========================
    #[external(v0)]
    fn withdraw(ref self: Storage, amount: u256) {
        assert(amount > 0, 'Withdraw: amount must be > 0');

        let caller = get_caller_address();
        let user_balance = self.balances.read(caller);

        assert(user_balance >= amount, 'Withdraw: insufficient stake');

        let token = self.token.read();
        let erc20 = IERC20Dispatcher { contract_address: token };

        // Transfer tokens back to user
        erc20.transfer(caller, amount);

        self.balances.write(caller, user_balance - amount);

        let prev_total = self.total_staked.read();
        self.total_staked.write(prev_total - amount);

        self.emit(Event::Withdrawn { user: caller, amount });
    }

    // =========================
    // VIEW FUNCTIONS
    // =========================
    #[view]
    fn balance_of(self: @Storage, user: ContractAddress) -> u256 {
        self.balances.read(user)
    }

    #[view]
    fn total_staked(self: @Storage) -> u256 {
        self.total_staked.read()
    }
}
