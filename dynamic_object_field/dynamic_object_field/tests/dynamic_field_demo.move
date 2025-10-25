module dynamic_object_field::dynamic_object_field_demo;

use sui::dynamic_object_field as ofield;
use sui::object::{Self, UID};
use sui::tx_context;

/// 親オブジェクト
public struct Parent has key, store {
    id: UID,
}

/// 子オブジェクト（DOFは Value に key + store が必要）
public struct Child has key, store {
    id: UID,
    count: u64,
}

/// 1️⃣ 親を新規作成して返す
#[allow(lint(self_transfer))]
public fun create_parent(ctx: &mut tx_context::TxContext) {
    let parent = Parent { id: object::new(ctx) };
    sui::transfer::public_transfer(parent, tx_context::sender(ctx));
}

/// 2️⃣-A 独立した子オブジェクトを作成（通常のtransfer）
#[allow(lint(self_transfer))]
public fun create_independent_child(ctx: &mut tx_context::TxContext) {
    let child = Child {
        id: object::new(ctx),
        count: 0,
    };
    sui::transfer::public_transfer(child, tx_context::sender(ctx));
}

/// 2️⃣-B 既存の子オブジェクトを親の Dynamic Object Field に設定
public fun attach_child_to_parent(parent: &mut Parent, child: Child) {
    // DOF：Name（ここでは b"child"）＋ Value（Child）で登録
    ofield::add(&mut parent.id, b"child", child);
}

/// 2️⃣ 子を作り、親に Dynamic Object Field として追加
public fun add_child(parent: &mut Parent, ctx: &mut tx_context::TxContext) {
    let child = Child {
        id: object::new(ctx),
        count: 0,
    };
    ofield::add(&mut parent.id, b"child", child);
}
