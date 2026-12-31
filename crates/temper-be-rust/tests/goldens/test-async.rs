use std::sync::OnceLock;

#[cfg(test)]
use std::sync::{Arc, RwLock};

pub(crate) fn init() -> temper_core::Result<()> {
    static INIT_ONCE: OnceLock<temper_core::Result<()>> = OnceLock::new();
    INIT_ONCE.get_or_init(|| Ok(())).clone()
}

#[cfg(test)]
pub(crate) fn soon(n: i32) -> temper_core::Promise<i32> {
    let pb: temper_core::PromiseBuilder<i32> = temper_core::PromiseBuilder::new();
    crate::support::run_async({
        let pb = pb.clone();
        Arc::new(move || {
            let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            temper_core::SafeGenerator::from_fn({
                let pb = pb.clone();
                let case_index = case_index.clone();
                Arc::new(move |_generator: temper_core::SafeGenerator<()>| {
                    let case_index_local = temper_core::read_locked(&case_index);
                    *case_index.write().unwrap() = -1;
                    if case_index_local == 0 {
                        pb.complete(n);
                        None
                    } else {
                        None
                    }
                })
            })
        })
    });
    pb.promise()
}

#[cfg(test)]
pub(crate) fn broken() -> temper_core::Promise<i32> {
    let pb: temper_core::PromiseBuilder<i32> = temper_core::PromiseBuilder::new();
    pb.break_promise();
    pb.promise()
}

#[cfg(test)]
mod tests {
    use std::sync::Arc;
    use std::sync::RwLock;

    #[test]
    fn an_async_block() -> temper_core::Result<()> {
        crate::init(None)?;
        temper_std::init(None)?;
        let test = temper_std::testing::Test::new();
        let work = temper_core::TestWork::begin();
        crate::support::run_async({
            let test = test.clone();
            Arc::new(move || {
                let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                temper_core::SafeGenerator::from_fn({
                    let test = test.clone();
                    let case_index = case_index.clone();
                    Arc::new(move |_generator: temper_core::SafeGenerator<()>| {
                        let case_index_local = temper_core::read_locked(&case_index);
                        *case_index.write().unwrap() = -1;
                        if case_index_local == 0 {
                            test.assert(
                                1i32.wrapping_add(1) == 2,
                                Arc::new(move || Arc::new("not shown".to_string())),
                            );
                            None
                        } else {
                            None
                        }
                    })
                })
            })
        });
        work.finish(crate::support::config().runner());
        test.soft_fail_to_hard()
    }

    #[test]
    fn a_later_turn() -> temper_core::Result<()> {
        crate::init(None)?;
        temper_std::init(None)?;
        let test = temper_std::testing::Test::new();
        let work = temper_core::TestWork::begin();
        let pb: temper_core::PromiseBuilder<i32> = temper_core::PromiseBuilder::new();
        crate::support::run_async({
            let test = test.clone();
            let pb = pb.clone();
            Arc::new(move || {
                let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let n: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let awaited: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                    Arc::new(RwLock::new(None));
                temper_core::SafeGenerator::from_fn({
                    let test = test.clone();
                    let pb = pb.clone();
                    let n = n.clone();
                    let case_index = case_index.clone();
                    let awaited = awaited.clone();
                    Arc::new(move |generator: temper_core::SafeGenerator<()>| loop {
                        let case_index_local = temper_core::read_locked(&case_index);
                        *case_index.write().unwrap() = -1;
                        match case_index_local {
                            0 => {
                                *awaited.write().unwrap() = Some(pb.promise());
                                *case_index.write().unwrap() = 3;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            1 => {
                                *n.write().unwrap() = -1;
                                *case_index.write().unwrap() = 2;
                            }
                            2 => {
                                test.assert(temper_core::read_locked(&n) == 1, {
                                    let n = n.clone();
                                    Arc::new(move || {
                                        Arc::new(format!(
                                            "later turn got {}",
                                            temper_core::read_locked(&n)
                                        ))
                                    })
                                });
                                return None;
                            }
                            3 => {
                                if (|| {
                                    *n.write().unwrap() = temper_core::read_locked(&awaited)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    *case_index.write().unwrap() = 2;
                                    Ok::<_, temper_core::Error>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 1;
                                    };
                                }
                            }
                            _ => {
                                return None;
                            }
                        }
                    })
                })
            })
        });
        crate::support::run_async({
            let pb = pb.clone();
            Arc::new(move || {
                let case_index2: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                temper_core::SafeGenerator::from_fn({
                    let pb = pb.clone();
                    let case_index2 = case_index2.clone();
                    Arc::new(move |_generator: temper_core::SafeGenerator<()>| {
                        let case_index_local = temper_core::read_locked(&case_index2);
                        *case_index2.write().unwrap() = -1;
                        if case_index_local == 0 {
                            pb.complete(1);
                            None
                        } else {
                            None
                        }
                    })
                })
            })
        });
        work.finish(crate::support::config().runner());
        test.soft_fail_to_hard()
    }

    #[test]
    fn awaits() -> temper_core::Result<()> {
        crate::init(None)?;
        temper_std::init(None)?;
        let test = temper_std::testing::Test::new();
        let work = temper_core::TestWork::begin();
        let t = test.clone();
        t.begin_awaiting();
        crate::support::run_async({
            let test = test.clone();
            let t = t.clone();
            Arc::new(move || {
                let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let n: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let actual: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let expected: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let actual2: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let expected2: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let r: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let actual3: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let expected3: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let awaited: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                    Arc::new(RwLock::new(None));
                let t2: Arc<RwLock<bool>> = Arc::new(RwLock::new(false));
                let t3: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let awaited2: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                    Arc::new(RwLock::new(None));
                let awaited3: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                    Arc::new(RwLock::new(None));
                let awaited4: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                    Arc::new(RwLock::new(None));
                temper_core::SafeGenerator::from_fn({
                    let test = test.clone();
                    let t = t.clone();
                    let n = n.clone();
                    let actual = actual.clone();
                    let expected = expected.clone();
                    let actual2 = actual2.clone();
                    let expected2 = expected2.clone();
                    let r = r.clone();
                    let actual3 = actual3.clone();
                    let expected3 = expected3.clone();
                    let case_index = case_index.clone();
                    let awaited = awaited.clone();
                    let t2 = t2.clone();
                    let t3 = t3.clone();
                    let awaited2 = awaited2.clone();
                    let awaited3 = awaited3.clone();
                    let awaited4 = awaited4.clone();
                    Arc::new(move |generator: temper_core::SafeGenerator<()>| loop {
                        let case_index_local = temper_core::read_locked(&case_index);
                        *case_index.write().unwrap() = -1;
                        match case_index_local {
                            0 => {
                                *awaited.write().unwrap() = Some(super::soon(1));
                                *case_index.write().unwrap() = 2;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            1 => {
                                t.end_awaiting(true);
                                *case_index.write().unwrap() = -1;
                            }
                            2 => {
                                'orelse: {
                                    *n.write().unwrap() = if let Ok(v) =
                                        temper_core::read_locked(&awaited).as_ref().unwrap().get()
                                    {
                                        v
                                    } else {
                                        break 'orelse;
                                    };
                                    *actual.write().unwrap() = temper_core::read_locked(&n);
                                    *expected.write().unwrap() = 1;
                                    test.assert(
                                        temper_core::read_locked(&actual)
                                            == temper_core::read_locked(&expected),
                                        {
                                            let actual = actual.clone();
                                            let expected = expected.clone();
                                            Arc::new(move || {
                                                Arc::new(format!(
                                                    "expected n == ({}) not ({})",
                                                    temper_core::read_locked(&expected),
                                                    temper_core::read_locked(&actual)
                                                ))
                                            })
                                        },
                                    );
                                    *awaited2.write().unwrap() =
                                        Some(super::soon(temper_core::read_locked(&n)));
                                    *case_index.write().unwrap() = 3;
                                    crate::support::awake_upon(
                                        temper_core::read_locked(&awaited2).unwrap(),
                                        generator.clone(),
                                    );
                                    return Some(());
                                }
                                {
                                    *case_index.write().unwrap() = 1;
                                };
                            }
                            3 => {
                                if (|| {
                                    *t3.write().unwrap() = temper_core::read_locked(&awaited2)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    *t2.write().unwrap() = temper_core::read_locked(&t3) == 1;
                                    if temper_core::read_locked(&t2) {
                                        *case_index.write().unwrap() = 4;
                                    } else {
                                        *case_index.write().unwrap() = 6;
                                    }
                                    Ok::<_, temper_core::Error>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 1;
                                    };
                                }
                            }
                            4 => {
                                *awaited3.write().unwrap() = Some(super::soon(2));
                                *case_index.write().unwrap() = 7;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited3).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            5 => {
                                *awaited4.write().unwrap() = Some(super::broken());
                                *case_index.write().unwrap() = 10;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited4).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            6 => {
                                test.assert(
                                    false,
                                    Arc::new(move || Arc::new("expected false".to_string())),
                                );
                                *case_index.write().unwrap() = 5;
                            }
                            7 => {
                                if (|| {
                                    *actual2.write().unwrap() = temper_core::read_locked(&awaited3)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    *expected2.write().unwrap() = 2;
                                    test.assert(
                                        temper_core::read_locked(&actual2)
                                            == temper_core::read_locked(&expected2),
                                        {
                                            let actual2 = actual2.clone();
                                            let expected2 = expected2.clone();
                                            Arc::new(move || {
                                                Arc::new(format!(
                                                    "expected await soon(2) == ({}) not ({})",
                                                    temper_core::read_locked(&expected2),
                                                    temper_core::read_locked(&actual2)
                                                ))
                                            })
                                        },
                                    );
                                    *case_index.write().unwrap() = 5;
                                    Ok::<_, temper_core::Error>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 1;
                                    };
                                }
                            }
                            8 => {
                                *r.write().unwrap() = 5;
                                *case_index.write().unwrap() = 9;
                            }
                            9 => {
                                *actual3.write().unwrap() = temper_core::read_locked(&r);
                                *expected3.write().unwrap() = 5;
                                test.assert(
                                    temper_core::read_locked(&actual3)
                                        == temper_core::read_locked(&expected3),
                                    {
                                        let actual3 = actual3.clone();
                                        let expected3 = expected3.clone();
                                        Arc::new(move || {
                                            Arc::new(format!(
                                                "expected r == ({}) not ({})",
                                                temper_core::read_locked(&expected3),
                                                temper_core::read_locked(&actual3)
                                            ))
                                        })
                                    },
                                );
                                t.end_awaiting(false);
                                *case_index.write().unwrap() = -1;
                            }
                            10 => {
                                if (|| {
                                    *r.write().unwrap() = temper_core::read_locked(&awaited4)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    *case_index.write().unwrap() = 9;
                                    Ok::<_, temper_core::Error>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 8;
                                    };
                                }
                            }
                            _ => {
                                return None;
                            }
                        }
                    })
                })
            })
        });
        work.finish(crate::support::config().runner());
        test.soft_fail_to_hard()
    }

    #[test]
    fn returns_after_an_await() -> temper_core::Result<()> {
        crate::init(None)?;
        temper_std::init(None)?;
        let t = temper_std::testing::Test::new();
        let work = temper_core::TestWork::begin();
        let t2 = t.clone();
        t2.begin_awaiting();
        crate::support::run_async({
            let t = t.clone();
            let t2 = t2.clone();
            Arc::new(move || {
                let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let t3: Arc<RwLock<bool>> = Arc::new(RwLock::new(false));
                let t4: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let awaited: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                    Arc::new(RwLock::new(None));
                temper_core::SafeGenerator::from_fn({
                    let t = t.clone();
                    let t2 = t2.clone();
                    let case_index = case_index.clone();
                    let t3 = t3.clone();
                    let t4 = t4.clone();
                    let awaited = awaited.clone();
                    Arc::new(move |generator: temper_core::SafeGenerator<()>| loop {
                        let case_index_local = temper_core::read_locked(&case_index);
                        *case_index.write().unwrap() = -1;
                        match case_index_local {
                            0 => {
                                *awaited.write().unwrap() = Some(super::soon(1));
                                *case_index.write().unwrap() = 2;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            1 => {
                                t2.end_awaiting(true);
                                *case_index.write().unwrap() = -1;
                            }
                            2 => {
                                if (|| {
                                    *t4.write().unwrap() = temper_core::read_locked(&awaited)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    *t3.write().unwrap() = temper_core::read_locked(&t4) == 1;
                                    if temper_core::read_locked(&t3) {
                                        *case_index.write().unwrap() = 3;
                                    } else {
                                        *case_index.write().unwrap() = 4;
                                    }
                                    Ok::<_, temper_core::Error>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 1;
                                    };
                                }
                            }
                            3 => {
                                t2.end_awaiting(false);
                                return None;
                            }
                            4 => {
                                t.assert(
                                    false,
                                    Arc::new(move || Arc::new("unreached".to_string())),
                                );
                                t2.end_awaiting(false);
                                *case_index.write().unwrap() = -1;
                            }
                            _ => {
                                return None;
                            }
                        }
                    })
                })
            })
        });
        work.finish(crate::support::config().runner());
        t.soft_fail_to_hard()
    }

    #[test]
    fn awaits_in_a_loop() -> temper_core::Result<()> {
        crate::init(None)?;
        temper_std::init(None)?;
        let test = temper_std::testing::Test::new();
        let work = temper_core::TestWork::begin();
        let t = test.clone();
        t.begin_awaiting();
        crate::support::run_async({
            let test = test.clone();
            let t = t.clone();
            Arc::new(move || {
                let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let sum: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let i: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let k: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let actual: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let expected: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let actual2: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let expected2: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let awaited: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                    Arc::new(RwLock::new(None));
                temper_core::SafeGenerator::from_fn({
                    let test = test.clone();
                    let t = t.clone();
                    let sum = sum.clone();
                    let i = i.clone();
                    let k = k.clone();
                    let actual = actual.clone();
                    let expected = expected.clone();
                    let actual2 = actual2.clone();
                    let expected2 = expected2.clone();
                    let case_index = case_index.clone();
                    let awaited = awaited.clone();
                    Arc::new(move |generator: temper_core::SafeGenerator<()>| loop {
                        let case_index_local = temper_core::read_locked(&case_index);
                        *case_index.write().unwrap() = -1;
                        match case_index_local {
                            0 => {
                                *sum.write().unwrap() = 0;
                                *i.write().unwrap() = 0;
                                *case_index.write().unwrap() = 2;
                            }
                            1 => {
                                t.end_awaiting(true);
                                *case_index.write().unwrap() = -1;
                            }
                            2 => {
                                if temper_core::read_locked(&i) < 4 {
                                    *case_index.write().unwrap() = 3;
                                } else {
                                    *case_index.write().unwrap() = 4;
                                }
                            }
                            3 => {
                                if temper_core::read_locked(&i) == 1 {
                                    *i.write().unwrap() =
                                        temper_core::read_locked(&i).wrapping_add(1);
                                    *case_index.write().unwrap() = 2;
                                    continue;
                                }
                                if temper_core::read_locked(&i) == 3 {
                                    *case_index.write().unwrap() = 4;
                                    continue;
                                }
                                *case_index.write().unwrap() = 7;
                            }
                            4 => {
                                *actual2.write().unwrap() = temper_core::read_locked(&sum);
                                *expected2.write().unwrap() = 2;
                                test.assert(
                                    temper_core::read_locked(&actual2)
                                        == temper_core::read_locked(&expected2),
                                    {
                                        let actual2 = actual2.clone();
                                        let expected2 = expected2.clone();
                                        Arc::new(move || {
                                            Arc::new(format!(
                                                "expected sum == ({}) not ({})",
                                                temper_core::read_locked(&expected2),
                                                temper_core::read_locked(&actual2)
                                            ))
                                        })
                                    },
                                );
                                t.end_awaiting(false);
                                *case_index.write().unwrap() = -1;
                            }
                            5 => {
                                *k.write().unwrap() = -1;
                                *case_index.write().unwrap() = 6;
                            }
                            6 => {
                                *actual.write().unwrap() = temper_core::read_locked(&k);
                                *expected.write().unwrap() = temper_core::read_locked(&i);
                                test.assert(
                                    temper_core::read_locked(&actual)
                                        == temper_core::read_locked(&expected),
                                    {
                                        let actual3 = temper_core::read_locked(&actual);
                                        let expected3 = temper_core::read_locked(&expected);
                                        Arc::new(move || {
                                            Arc::new(format!(
                                                "expected k == ({expected3}) not ({actual3})"
                                            ))
                                        })
                                    },
                                );
                                *sum.write().unwrap() = temper_core::read_locked(&sum)
                                    .wrapping_add(temper_core::read_locked(&k));
                                *i.write().unwrap() = temper_core::read_locked(&i).wrapping_add(1);
                                *case_index.write().unwrap() = 2;
                            }
                            7 => {
                                *awaited.write().unwrap() =
                                    Some(super::soon(temper_core::read_locked(&i)));
                                *case_index.write().unwrap() = 8;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            8 => {
                                if (|| {
                                    *k.write().unwrap() = temper_core::read_locked(&awaited)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    *case_index.write().unwrap() = 6;
                                    Ok::<_, temper_core::Error>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 5;
                                    };
                                }
                            }
                            _ => {
                                return None;
                            }
                        }
                    })
                })
            })
        });
        work.finish(crate::support::config().runner());
        test.soft_fail_to_hard()
    }
}
