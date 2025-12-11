use starknet::testing::{contract_address_const, set_caller_address};
use starknet::ContractAddress;

use erc20Contract::BasicERC20;
use staking::ERC20Staking;

// =========================
// STAKING TEST
// =========================

#[test]
fn test_stake_and_withdraw() {
    let owner: ContractAddress = contract_address_const::<0x1>();
    let user: ContractAddress = contract_address_const::<0x2>();

    let initial_supply = 1_000.into();
    let stake_amount = 300.into();
    let withdraw_amount = 100.into();

    // ========================
    // DEPLOY ERC20
    // ========================
    let erc20 = BasicERC20::BasicERC20Dispatcher {
        contract_address: contract_address_const::<0x10>(),
    };

    erc20.constructor(initial_supply, user);

    // ========================
    // DEPLOY STAKING
    // ========================
    let staking = ERC20Staking::ERC20StakingDispatcher {
        contract_address: contract_address_const::<0x20>(),
    };

    staking.constructor(contract_address_const::<0x10>());

    // ========================
    // USER APPROVES STAKING
    // ========================
    set_caller_address(user);
    erc20.approve(contract_address_const::<0x20>(), stake_amount);

    // ========================
    // USER STAKES
    // ========================
    staking.stake(stake_amount);

    let staked_balance = staking.balance_of(user);
    assert(staked_balance == stake_amount, 'Stake: balance mismatch');

    // ========================
    // USER WITHDRAWS
    // ========================
    staking.withdraw(withdraw_amount);

    let final_balance = staking.balance_of(user);
    assert(final_balance == stake_amount - withdraw_amount, 'Withdraw: balance mismatch');
}
