module stats_field_demo::simple_hp_demo;

use sui::dynamic_field as df;
use sui::event;
use sui::tx_context as tx;

// ※ object::new / transfer::public_transfer / UID はデフォルトで参照できます

/// 親オブジェクト（ただの箱）
public struct Parent has key, store {
    id: UID,
}

/// HP表示イベント
public struct ShowHP has copy, drop { hp: u64 }

/// MP表示イベント
public struct ShowMP has copy, drop { mp: u64 }

/// ① 親を作るだけ（HP/MP はまだ入れていない）
#[allow(lint(self_transfer))]
public fun create_parent(ctx: &mut TxContext) {
    let parent = Parent { id: object::new(ctx) };
    transfer::public_transfer(parent, tx::sender(ctx));
}

/// ②-HP HP をセット（なければ追加／あれば上書き）
public fun set_hp(parent: &mut Parent, hp: u64) {
    if (df::exists_(&parent.id, b"hp")) {
        let r = df::borrow_mut<_, u64>(&mut parent.id, b"hp");
        *r = hp;
    } else {
        df::add(&mut parent.id, b"hp", hp);
    }
}

/// ②-MP MP をセット（なければ追加／あれば上書き）
public fun set_mp(parent: &mut Parent, mp: u64) {
    if (df::exists_(&parent.id, b"mp")) {
        let r = df::borrow_mut<_, u64>(&mut parent.id, b"mp");
        *r = mp;
    } else {
        df::add(&mut parent.id, b"mp", mp);
    }
}

/// ③-HP HP を表示（イベントに出す）
public fun show_hp(parent: &Parent) {
    if (df::exists_(&parent.id, b"hp")) {
        let r = df::borrow<_, u64>(&parent.id, b"hp");
        event::emit(ShowHP { hp: *r });
    } else {
        event::emit(ShowHP { hp: 0 });
    }
}

/// ③-MP MP を表示（イベントに出す）
public fun show_mp(parent: &Parent) {
    if (df::exists_(&parent.id, b"mp")) {
        let r = df::borrow<_, u64>(&parent.id, b"mp");
        event::emit(ShowMP { mp: *r });
    } else {
        event::emit(ShowMP { mp: 0 });
    }
}
