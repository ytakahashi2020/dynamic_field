module my::dynamic_field_demo;

use sui::dynamic_field as df;

/// 親オブジェクト
public struct Parent has key, store {
    id: UID,
}

/// 子オブジェクト
public struct Child has key, store {
    id: UID,
    count: u64,
}

/// 1️⃣ 親を新規作成して返す
#[allow(lint(self_transfer))]
public fun create_parent(ctx: &mut sui::tx_context::TxContext) {
    let parent = Parent { id: sui::object::new(ctx) };
    sui::transfer::public_transfer(parent, sui::tx_context::sender(ctx));
}

/// 2️⃣-A 独立した子オブジェクトを作成（通常のtransfer）
#[allow(lint(self_transfer))]
public fun create_independent_child(ctx: &mut sui::tx_context::TxContext) {
    let child = Child {
        id: sui::object::new(ctx),
        count: 0,
    };
    sui::transfer::public_transfer(child, sui::tx_context::sender(ctx));
}

/// 2️⃣-B 既存の子オブジェクトを親のDynamic Fieldに設定
public fun attach_child_to_parent(parent: &mut Parent, child: Child) {
    df::add(&mut parent.id, b"child", child);
}

/// 2️⃣ 子を作り、親に Dynamic Field として追加（従来版）
public fun add_child(parent: &mut Parent, ctx: &mut sui::tx_context::TxContext) {
    let child = Child {
        id: sui::object::new(ctx),
        count: 0,
    };
    df::add(&mut parent.id, b"child", child);
}

/// 3️⃣ Dynamic Field が存在するか確認（view）
public fun has_child(parent: &Parent): bool {
    df::exists_(&parent.id, b"child")
}

/// 3️⃣-2 結果をイベントで出力する版
public fun check_child(parent: &Parent) {
    let exists = df::exists_(&parent.id, b"child");
    sui::event::emit(ChildCheckResult { exists });
}

public struct ChildCheckResult has copy, drop {
    exists: bool,
}

/// 4️⃣ 子を削除して解放
public fun remove_child(parent: &mut Parent) {
    let Child { id, count: _ } = df::remove<_, Child>(&mut parent.id, b"child");
    sui::object::delete(id);
}

/// 5️⃣ 親経由でのみアクセス可能 - カウントを読み取り
public fun get_child_count(parent: &Parent): u64 {
    let child_ref = df::borrow<_, Child>(&parent.id, b"child");
    child_ref.count
}

/// 6️⃣ 親経由でのみアクセス可能 - カウントを増加
public fun increment_child_count(parent: &mut Parent) {
    let child_ref = df::borrow_mut<_, Child>(&mut parent.id, b"child");
    child_ref.count = child_ref.count + 1;
}

/// 7️⃣ 結果をイベントで出力（カウント値確認用）
public fun check_child_count(parent: &Parent) {
    if (has_child(parent)) {
        let count = get_child_count(parent);
        sui::event::emit(ChildCountResult { count });
    } else {
        sui::event::emit(ChildCountResult { count: 999 }); // 存在しない場合は999
    }
}

public struct ChildCountResult has copy, drop {
    count: u64,
}
