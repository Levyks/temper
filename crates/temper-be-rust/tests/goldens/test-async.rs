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
#[derive(Clone, Debug)]
pub(crate) enum PortError {
    PortClosed(PortClosed),
}

#[cfg(test)]
temper_core::impl_failure_enum!(PortError, PortClosed(PortClosed));

#[cfg(test)]
struct PortClosedStruct {
    #[allow(dead_code)]
    port: i32,
    cause: temper_core::Cause,
}

#[cfg(test)]
#[derive(Clone)]
pub(crate) struct PortClosed(Arc<PortClosedStruct>);

#[cfg(test)]
impl PortClosed {
    pub fn new(port: i32) -> PortClosed {
        PortClosed(Arc::new(PortClosedStruct {
            port,
            cause: temper_core::Cause::new(),
        }))
    }

    pub fn message(&self) -> Arc<String> {
        Arc::new(format!("port closed (port: {})", self.0.port))
    }
}

#[cfg(test)]
temper_core::impl_failure!(PortClosed, message, cause);

#[cfg(test)]
temper_core::impl_any_value_trait!(PortClosed, [PortError]);

#[cfg(test)]
pub(crate) fn open(port: i32) -> Result<i32, PortClosed> {
    Err(PortClosed::new(port))
}

#[cfg(test)]
mod tests {
    use std::sync::Arc;
    use std::sync::RwLock;

    #[test]
    fn fails_in_an_async_block() -> temper_core::Result<()> {
        crate::init(None)?;
        temper_std::init(None)?;
        let test = temper_std::testing::Test::new();
        let work = temper_core::TestWork::begin(crate::support::config().runner());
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
                                1i32.wrapping_add(1) == 3,
                                Arc::new(move || Ok(Arc::new("failed in async".to_string()))),
                            );
                            None
                        } else {
                            None
                        }
                    })
                })
            })
        });
        work.finish();
        test.soft_fail_to_hard();
        Ok(())
    }

    #[test]
    fn passes_in_an_async_block() -> temper_core::Result<()> {
        crate::init(None)?;
        temper_std::init(None)?;
        let test = temper_std::testing::Test::new();
        let work = temper_core::TestWork::begin(crate::support::config().runner());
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
                                Arc::new(move || Ok(Arc::new("not shown".to_string()))),
                            );
                            None
                        } else {
                            None
                        }
                    })
                })
            })
        });
        work.finish();
        test.soft_fail_to_hard();
        Ok(())
    }

    #[test]
    fn fails_in_a_later_turn() -> temper_core::Result<()> {
        crate::init(None)?;
        temper_std::init(None)?;
        let test = temper_std::testing::Test::new();
        let work = temper_core::TestWork::begin(crate::support::config().runner());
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
                                test.assert(temper_core::read_locked(&n) == 2, {
                                    let n = n.clone();
                                    Arc::new(move || {
                                        Ok(Arc::new(format!(
                                            "later turn got {}",
                                            temper_core::read_locked(&n)
                                        )))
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
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 1;
                                        continue;
                                    };
                                }
                                *case_index.write().unwrap() = 2;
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
        work.finish();
        test.soft_fail_to_hard();
        Ok(())
    }

    #[test]
    fn passes_after_a_later_turn() -> temper_core::Result<()> {
        crate::init(None)?;
        temper_std::init(None)?;
        let test = temper_std::testing::Test::new();
        let work = temper_core::TestWork::begin(crate::support::config().runner());
        let actual = 1i32.wrapping_add(1);
        let expected: i32 = 2;
        test.assert(
            actual == expected,
            Arc::new(move || {
                Ok(Arc::new(format!(
                    "expected 1 + 1 == ({expected}) not ({actual})"
                )))
            }),
        );
        work.finish();
        test.soft_fail_to_hard();
        Ok(())
    }

    #[test]
    fn fails_hard_in_an_async_block() -> temper_core::Result<()> {
        crate::init(None)?;
        temper_std::init(None)?;
        let test = temper_std::testing::Test::new();
        let work = temper_core::TestWork::begin(crate::support::config().runner());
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
                            test.fail("failed hard in async");
                            panic!();
                        } else {
                            None
                        }
                    })
                })
            })
        });
        work.finish();
        test.soft_fail_to_hard();
        Ok(())
    }

    #[test]
    fn dies_in_an_async_block() -> temper_core::Result<()> {
        crate::init(None)?;
        temper_std::init(None)?;
        let test = temper_std::testing::Test::new();
        let work = temper_core::TestWork::begin(crate::support::config().runner());
        crate::support::run_async(Arc::new(move || {
            let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            temper_core::SafeGenerator::from_fn({
                let case_index = case_index.clone();
                Arc::new(move |_generator: temper_core::SafeGenerator<()>| {
                    let case_index_local = temper_core::read_locked(&case_index);
                    *case_index.write().unwrap() = -1;
                    if case_index_local == 0 {
                        panic!();
                    } else {
                        None
                    }
                })
            })
        }));
        work.finish();
        test.soft_fail_to_hard();
        Ok(())
    }

    #[test]
    fn passes_after() -> temper_core::Result<()> {
        crate::init(None)?;
        temper_std::init(None)?;
        let test = temper_std::testing::Test::new();
        let work = temper_core::TestWork::begin(crate::support::config().runner());
        let actual = 1i32.wrapping_add(1);
        let expected: i32 = 2;
        test.assert(
            actual == expected,
            Arc::new(move || {
                Ok(Arc::new(format!(
                    "expected 1 + 1 == ({expected}) not ({actual})"
                )))
            }),
        );
        work.finish();
        test.soft_fail_to_hard();
        Ok(())
    }

    #[test]
    fn waits_on_nothing() -> temper_core::Result<()> {
        crate::init(None)?;
        temper_std::init(None)?;
        let test = temper_std::testing::Test::new();
        let work = temper_core::TestWork::begin(crate::support::config().runner());
        let never: temper_core::PromiseBuilder<i32> = temper_core::PromiseBuilder::new();
        crate::support::run_async({
            let test = test.clone();
            let never = never.clone();
            Arc::new(move || {
                let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let n: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let awaited: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                    Arc::new(RwLock::new(None));
                temper_core::SafeGenerator::from_fn({
                    let test = test.clone();
                    let never = never.clone();
                    let n = n.clone();
                    let case_index = case_index.clone();
                    let awaited = awaited.clone();
                    Arc::new(move |generator: temper_core::SafeGenerator<()>| loop {
                        let case_index_local = temper_core::read_locked(&case_index);
                        *case_index.write().unwrap() = -1;
                        match case_index_local {
                            0 => {
                                *awaited.write().unwrap() = Some(never.promise());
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
                                test.assert(false, {
                                    let n = n.clone();
                                    Arc::new(move || {
                                        Ok(Arc::new(format!(
                                            "ran {}",
                                            temper_core::read_locked(&n)
                                        )))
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
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 1;
                                        continue;
                                    };
                                }
                                *case_index.write().unwrap() = 2;
                            }
                            _ => {
                                return None;
                            }
                        }
                    })
                })
            })
        });
        work.finish();
        test.soft_fail_to_hard();
        Ok(())
    }

    #[test]
    fn own_failure_wins() -> temper_core::Result<()> {
        crate::init(None)?;
        temper_std::init(None)?;
        let test = temper_std::testing::Test::new();
        let work = temper_core::TestWork::begin(crate::support::config().runner());
        test.assert(
            false,
            Arc::new(move || Ok(Arc::new("soft failure".to_string()))),
        );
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
                            test.fail("async failure");
                            panic!();
                        } else {
                            None
                        }
                    })
                })
            })
        });
        let ls: temper_core::List<i32> = Arc::new(vec![1]);
        let actual = temper_core::ListedTrait::get(&ls, 5);
        let expected: i32 = 1;
        test.assert(
            actual == expected,
            Arc::new(move || {
                Ok(Arc::new(format!(
                    "expected ls[5] == ({expected}) not ({actual})"
                )))
            }),
        );
        work.finish();
        test.soft_fail_to_hard();
        Ok(())
    }

    #[test]
    fn awaits() -> temper_core::Result<()> {
        crate::init(None)?;
        temper_std::init(None)?;
        let test = temper_std::testing::Test::new();
        let work = temper_core::TestWork::begin(crate::support::config().runner());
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
                let e: Arc<RwLock<Option<temper_core::BrokenPromise>>> =
                    Arc::new(RwLock::new(None));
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
                    let e = e.clone();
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
                                t.end_awaiting(Some(
                                    temper_core::read_locked(&e).as_ref().unwrap().message(),
                                ));
                                *case_index.write().unwrap() = -1;
                            }
                            2 => {
                                if let Err(failure) = (|| {
                                    *n.write().unwrap() = temper_core::read_locked(&awaited)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    *actual.write().unwrap() = temper_core::read_locked(&n);
                                    *expected.write().unwrap() = 1;
                                    test.assert(
                                        temper_core::read_locked(&actual)
                                            == temper_core::read_locked(&expected),
                                        {
                                            let actual = actual.clone();
                                            let expected = expected.clone();
                                            Arc::new(move || {
                                                Ok(Arc::new(format!(
                                                    "expected n == ({}) not ({})",
                                                    temper_core::read_locked(&expected),
                                                    temper_core::read_locked(&actual)
                                                )))
                                            })
                                        },
                                    );
                                    *awaited2.write().unwrap() =
                                        Some(super::soon(temper_core::read_locked(&n)));
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })() {
                                    *e.write().unwrap() = Some(failure.clone());
                                    *case_index.write().unwrap() = 1;
                                    continue;
                                }
                                *case_index.write().unwrap() = 3;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited2).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            3 => {
                                if let Err(failure) = (|| {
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
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })() {
                                    *e.write().unwrap() = Some(failure.clone());
                                    *case_index.write().unwrap() = 1;
                                    continue;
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
                                    Arc::new(move || Ok(Arc::new("expected false".to_string()))),
                                );
                                *case_index.write().unwrap() = 5;
                            }
                            7 => {
                                if let Err(failure) = (|| {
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
                                                Ok(Arc::new(format!(
                                                    "expected await soon(2) == ({}) not ({})",
                                                    temper_core::read_locked(&expected2),
                                                    temper_core::read_locked(&actual2)
                                                )))
                                            })
                                        },
                                    );
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })() {
                                    *e.write().unwrap() = Some(failure.clone());
                                    *case_index.write().unwrap() = 1;
                                    continue;
                                }
                                *case_index.write().unwrap() = 5;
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
                                            Ok(Arc::new(format!(
                                                "expected r == ({}) not ({})",
                                                temper_core::read_locked(&expected3),
                                                temper_core::read_locked(&actual3)
                                            )))
                                        })
                                    },
                                );
                                t.end_awaiting(None::<Arc<String>>);
                                *case_index.write().unwrap() = -1;
                            }
                            10 => {
                                if (|| {
                                    *r.write().unwrap() = temper_core::read_locked(&awaited4)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 8;
                                        continue;
                                    };
                                }
                                *case_index.write().unwrap() = 9;
                            }
                            _ => {
                                return None;
                            }
                        }
                    })
                })
            })
        });
        work.finish();
        test.soft_fail_to_hard();
        Ok(())
    }

    #[test]
    fn returns_after_an_await() -> temper_core::Result<()> {
        crate::init(None)?;
        temper_std::init(None)?;
        let t = temper_std::testing::Test::new();
        let work = temper_core::TestWork::begin(crate::support::config().runner());
        let t2 = t.clone();
        t2.begin_awaiting();
        crate::support::run_async({
            let t = t.clone();
            let t2 = t2.clone();
            Arc::new(move || {
                let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let e: Arc<RwLock<Option<temper_core::BrokenPromise>>> =
                    Arc::new(RwLock::new(None));
                let t3: Arc<RwLock<bool>> = Arc::new(RwLock::new(false));
                let t4: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let awaited: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                    Arc::new(RwLock::new(None));
                temper_core::SafeGenerator::from_fn({
                    let t = t.clone();
                    let t2 = t2.clone();
                    let e = e.clone();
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
                                t2.end_awaiting(Some(
                                    temper_core::read_locked(&e).as_ref().unwrap().message(),
                                ));
                                *case_index.write().unwrap() = -1;
                            }
                            2 => {
                                if let Err(failure) = (|| {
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
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })() {
                                    *e.write().unwrap() = Some(failure.clone());
                                    *case_index.write().unwrap() = 1;
                                    continue;
                                }
                            }
                            3 => {
                                t2.end_awaiting(None::<Arc<String>>);
                                return None;
                            }
                            4 => {
                                t.assert(
                                    false,
                                    Arc::new(move || Ok(Arc::new("unreached".to_string()))),
                                );
                                t2.end_awaiting(None::<Arc<String>>);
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
        work.finish();
        t.soft_fail_to_hard();
        Ok(())
    }

    #[test]
    fn returns_in_a_handler() -> temper_core::Result<()> {
        crate::init(None)?;
        temper_std::init(None)?;
        let test = temper_std::testing::Test::new();
        let work = temper_core::TestWork::begin(crate::support::config().runner());
        let t = test.clone();
        t.begin_awaiting();
        crate::support::run_async({
            let test = test.clone();
            let t = t.clone();
            Arc::new(move || {
                let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let n: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let held: Arc<RwLock<Option<i32>>> = Arc::new(RwLock::new(None));
                let m: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let held2: Arc<RwLock<Option<i32>>> = Arc::new(RwLock::new(None));
                let awaited: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                    Arc::new(RwLock::new(None));
                let awaited2: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                    Arc::new(RwLock::new(None));
                temper_core::SafeGenerator::from_fn({
                    let test = test.clone();
                    let t = t.clone();
                    let n = n.clone();
                    let held = held.clone();
                    let m = m.clone();
                    let held2 = held2.clone();
                    let case_index = case_index.clone();
                    let awaited = awaited.clone();
                    let awaited2 = awaited2.clone();
                    Arc::new(move |generator: temper_core::SafeGenerator<()>| loop {
                        let case_index_local = temper_core::read_locked(&case_index);
                        *case_index.write().unwrap() = -1;
                        match case_index_local {
                            0 => {
                                *held.write().unwrap() = None;
                                *case_index.write().unwrap() = 2;
                            }
                            1 => {
                                if temper_core::read_locked(&held).is_none() {
                                    t.end_awaiting(None::<Arc<String>>);
                                    return None;
                                } else {
                                    *n.write().unwrap() = temper_core::read_locked(&held).unwrap();
                                }
                                *held2.write().unwrap() = None;
                                *case_index.write().unwrap() = 5;
                            }
                            2 => {
                                *awaited.write().unwrap() = Some(super::soon(1));
                                *case_index.write().unwrap() = 3;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            3 => {
                                if (|| {
                                    *held.write().unwrap() = Some(
                                        temper_core::read_locked(&awaited)
                                            .as_ref()
                                            .unwrap()
                                            .get()?,
                                    );
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 1;
                                        continue;
                                    };
                                }
                                *case_index.write().unwrap() = 1;
                            }
                            4 => {
                                if temper_core::read_locked(&held2).is_none() {
                                    t.end_awaiting(None::<Arc<String>>);
                                    return None;
                                } else {
                                    *m.write().unwrap() = temper_core::read_locked(&held2).unwrap();
                                }
                                test.assert(false, {
                                    let n = n.clone();
                                    let m = m.clone();
                                    Arc::new(move || {
                                        Ok(Arc::new(format!(
                                            "went on {} {}",
                                            temper_core::read_locked(&n),
                                            temper_core::read_locked(&m)
                                        )))
                                    })
                                });
                                t.end_awaiting(None::<Arc<String>>);
                                return None;
                            }
                            5 => {
                                *awaited2.write().unwrap() = Some(super::broken());
                                *case_index.write().unwrap() = 6;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited2).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            6 => {
                                if (|| {
                                    *held2.write().unwrap() = Some(
                                        temper_core::read_locked(&awaited2)
                                            .as_ref()
                                            .unwrap()
                                            .get()?,
                                    );
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 4;
                                        continue;
                                    };
                                }
                                *case_index.write().unwrap() = 4;
                            }
                            _ => {
                                return None;
                            }
                        }
                    })
                })
            })
        });
        work.finish();
        test.soft_fail_to_hard();
        Ok(())
    }

    #[test]
    fn awaits_in_a_loop() -> temper_core::Result<()> {
        crate::init(None)?;
        temper_std::init(None)?;
        let test = temper_std::testing::Test::new();
        let work = temper_core::TestWork::begin(crate::support::config().runner());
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
                                *case_index.write().unwrap() = 1;
                            }
                            1 => {
                                if temper_core::read_locked(&i) < 4 {
                                    *case_index.write().unwrap() = 2;
                                } else {
                                    *case_index.write().unwrap() = 3;
                                }
                            }
                            2 => {
                                if temper_core::read_locked(&i) == 1 {
                                    *i.write().unwrap() =
                                        temper_core::read_locked(&i).wrapping_add(1);
                                    *case_index.write().unwrap() = 1;
                                    continue;
                                }
                                if temper_core::read_locked(&i) == 3 {
                                    *case_index.write().unwrap() = 3;
                                    continue;
                                }
                                *case_index.write().unwrap() = 6;
                            }
                            3 => {
                                *actual2.write().unwrap() = temper_core::read_locked(&sum);
                                *expected2.write().unwrap() = 2;
                                test.assert(
                                    temper_core::read_locked(&actual2)
                                        == temper_core::read_locked(&expected2),
                                    {
                                        let actual2 = actual2.clone();
                                        let expected2 = expected2.clone();
                                        Arc::new(move || {
                                            Ok(Arc::new(format!(
                                                "expected sum == ({}) not ({})",
                                                temper_core::read_locked(&expected2),
                                                temper_core::read_locked(&actual2)
                                            )))
                                        })
                                    },
                                );
                                t.end_awaiting(None::<Arc<String>>);
                                return None;
                            }
                            4 => {
                                *k.write().unwrap() = -1;
                                *case_index.write().unwrap() = 5;
                            }
                            5 => {
                                *actual.write().unwrap() = temper_core::read_locked(&k);
                                *expected.write().unwrap() = temper_core::read_locked(&i);
                                test.assert(
                                    temper_core::read_locked(&actual)
                                        == temper_core::read_locked(&expected),
                                    {
                                        let actual3 = temper_core::read_locked(&actual);
                                        let expected3 = temper_core::read_locked(&expected);
                                        Arc::new(move || {
                                            Ok(Arc::new(format!(
                                                "expected k == ({expected3}) not ({actual3})"
                                            )))
                                        })
                                    },
                                );
                                *sum.write().unwrap() = temper_core::read_locked(&sum)
                                    .wrapping_add(temper_core::read_locked(&k));
                                *i.write().unwrap() = temper_core::read_locked(&i).wrapping_add(1);
                                *case_index.write().unwrap() = 1;
                            }
                            6 => {
                                *awaited.write().unwrap() =
                                    Some(super::soon(temper_core::read_locked(&i)));
                                *case_index.write().unwrap() = 7;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            7 => {
                                if (|| {
                                    *k.write().unwrap() = temper_core::read_locked(&awaited)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 4;
                                        continue;
                                    };
                                }
                                *case_index.write().unwrap() = 5;
                            }
                            _ => {
                                return None;
                            }
                        }
                    })
                })
            })
        });
        work.finish();
        test.soft_fail_to_hard();
        Ok(())
    }

    #[test]
    fn fails_after_an_await() -> temper_core::Result<()> {
        crate::init(None)?;
        temper_std::init(None)?;
        let test = temper_std::testing::Test::new();
        let work = temper_core::TestWork::begin(crate::support::config().runner());
        let t = test.clone();
        t.begin_awaiting();
        crate::support::run_async({
            let test = test.clone();
            let t = t.clone();
            Arc::new(move || {
                let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let n: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let e: Arc<RwLock<Option<temper_core::BrokenPromise>>> =
                    Arc::new(RwLock::new(None));
                let awaited: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                    Arc::new(RwLock::new(None));
                temper_core::SafeGenerator::from_fn({
                    let test = test.clone();
                    let t = t.clone();
                    let n = n.clone();
                    let e = e.clone();
                    let case_index = case_index.clone();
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
                                t.end_awaiting(Some(
                                    temper_core::read_locked(&e).as_ref().unwrap().message(),
                                ));
                                *case_index.write().unwrap() = -1;
                            }
                            2 => {
                                if let Err(failure) = (|| {
                                    *n.write().unwrap() = temper_core::read_locked(&awaited)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    test.assert(temper_core::read_locked(&n) == 2, {
                                        let n = n.clone();
                                        Arc::new(move || {
                                            Ok(Arc::new(format!(
                                                "own await got {}",
                                                temper_core::read_locked(&n)
                                            )))
                                        })
                                    });
                                    t.end_awaiting(None::<Arc<String>>);
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })() {
                                    *e.write().unwrap() = Some(failure.clone());
                                    *case_index.write().unwrap() = 1;
                                    continue;
                                }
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
        work.finish();
        test.soft_fail_to_hard();
        Ok(())
    }

    #[test]
    fn fails_hard_after_an_await() -> temper_core::Result<()> {
        crate::init(None)?;
        temper_std::init(None)?;
        let test = temper_std::testing::Test::new();
        let work = temper_core::TestWork::begin(crate::support::config().runner());
        let t = test.clone();
        t.begin_awaiting();
        crate::support::run_async({
            let test = test.clone();
            let t = t.clone();
            Arc::new(move || {
                let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let n: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let e: Arc<RwLock<Option<temper_core::BrokenPromise>>> =
                    Arc::new(RwLock::new(None));
                let awaited: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                    Arc::new(RwLock::new(None));
                temper_core::SafeGenerator::from_fn({
                    let test = test.clone();
                    let t = t.clone();
                    let n = n.clone();
                    let e = e.clone();
                    let case_index = case_index.clone();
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
                                t.end_awaiting(Some(
                                    temper_core::read_locked(&e).as_ref().unwrap().message(),
                                ));
                                *case_index.write().unwrap() = -1;
                            }
                            2 => {
                                if let Err(failure) = (|| {
                                    *n.write().unwrap() = temper_core::read_locked(&awaited)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    test.assert_hard(temper_core::read_locked(&n) == 2, {
                                        let n = n.clone();
                                        Arc::new(move || {
                                            Ok(Arc::new(format!(
                                                "own hard got {}",
                                                temper_core::read_locked(&n)
                                            )))
                                        })
                                    });
                                    test.assert(
                                        false,
                                        Arc::new(move || Ok(Arc::new("went on".to_string()))),
                                    );
                                    t.end_awaiting(None::<Arc<String>>);
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })() {
                                    *e.write().unwrap() = Some(failure.clone());
                                    *case_index.write().unwrap() = 1;
                                    continue;
                                }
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
        work.finish();
        test.soft_fail_to_hard();
        Ok(())
    }

    #[test]
    fn awaits_a_broken_promise() -> temper_core::Result<()> {
        crate::init(None)?;
        temper_std::init(None)?;
        let test = temper_std::testing::Test::new();
        let work = temper_core::TestWork::begin(crate::support::config().runner());
        let t = test.clone();
        t.begin_awaiting();
        crate::support::run_async({
            let test = test.clone();
            let t = t.clone();
            Arc::new(move || {
                let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let e: Arc<RwLock<Option<temper_core::BrokenPromise>>> =
                    Arc::new(RwLock::new(None));
                let awaited: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                    Arc::new(RwLock::new(None));
                temper_core::SafeGenerator::from_fn({
                    let test = test.clone();
                    let t = t.clone();
                    let e = e.clone();
                    let case_index = case_index.clone();
                    let awaited = awaited.clone();
                    Arc::new(move |generator: temper_core::SafeGenerator<()>| loop {
                        let case_index_local = temper_core::read_locked(&case_index);
                        *case_index.write().unwrap() = -1;
                        match case_index_local {
                            0 => {
                                *awaited.write().unwrap() = Some(super::broken());
                                *case_index.write().unwrap() = 2;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            1 => {
                                t.end_awaiting(Some(
                                    temper_core::read_locked(&e).as_ref().unwrap().message(),
                                ));
                                *case_index.write().unwrap() = -1;
                            }
                            2 => {
                                if let Err(failure) = (|| {
                                    temper_core::read_locked(&awaited).as_ref().unwrap().get()?;
                                    test.assert(
                                        false,
                                        Arc::new(move || Ok(Arc::new("went on".to_string()))),
                                    );
                                    t.end_awaiting(None::<Arc<String>>);
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })() {
                                    *e.write().unwrap() = Some(failure.clone());
                                    *case_index.write().unwrap() = 1;
                                    continue;
                                }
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
        work.finish();
        test.soft_fail_to_hard();
        Ok(())
    }

    #[test]
    fn throws_after_an_await() -> temper_core::Result<()> {
        crate::init(None)?;
        temper_std::init(None)?;
        let test = temper_std::testing::Test::new();
        let work = temper_core::TestWork::begin(crate::support::config().runner());
        let t = test.clone();
        t.begin_awaiting();
        crate::support::run_async({
            let test = test.clone();
            let t = t.clone();
            Arc::new(move || {
                let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let n: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let e: Arc<RwLock<Option<Arc<dyn temper_core::Failure>>>> =
                    Arc::new(RwLock::new(None));
                let awaited: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                    Arc::new(RwLock::new(None));
                temper_core::SafeGenerator::from_fn({
                    let test = test.clone();
                    let t = t.clone();
                    let n = n.clone();
                    let e = e.clone();
                    let case_index = case_index.clone();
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
                                t.end_awaiting(Some(
                                    temper_core::read_locked(&e).as_ref().unwrap().message(),
                                ));
                                *case_index.write().unwrap() = -1;
                            }
                            2 => {
                                if let Err(failure) = (|| {
                                    *n.write().unwrap() = temper_core::read_locked(&awaited)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    super::open(temper_core::read_locked(&n))?;
                                    test.assert(
                                        false,
                                        Arc::new(move || Ok(Arc::new("went on".to_string()))),
                                    );
                                    t.end_awaiting(None::<Arc<String>>);
                                    Ok::<_, Arc<dyn temper_core::Failure>>(())
                                })() {
                                    *e.write().unwrap() = Some(failure.clone());
                                    *case_index.write().unwrap() = 1;
                                    continue;
                                }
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
        work.finish();
        test.soft_fail_to_hard();
        Ok(())
    }

    #[test]
    fn never_ends() -> temper_core::Result<()> {
        crate::init(None)?;
        temper_std::init(None)?;
        let test = temper_std::testing::Test::new();
        let work = temper_core::TestWork::begin(crate::support::config().runner());
        let t = test.clone();
        t.begin_awaiting();
        crate::support::run_async({
            let test = test.clone();
            let t = t.clone();
            Arc::new(move || {
                let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let e: Arc<RwLock<Option<temper_core::BrokenPromise>>> =
                    Arc::new(RwLock::new(None));
                let awaited: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                    Arc::new(RwLock::new(None));
                temper_core::SafeGenerator::from_fn({
                    let test = test.clone();
                    let t = t.clone();
                    let e = e.clone();
                    let case_index = case_index.clone();
                    let awaited = awaited.clone();
                    Arc::new(move |generator: temper_core::SafeGenerator<()>| loop {
                        let case_index_local = temper_core::read_locked(&case_index);
                        *case_index.write().unwrap() = -1;
                        match case_index_local {
                            0 => {
                                *awaited.write().unwrap() =
                                    Some(temper_core::PromiseBuilder::new().promise());
                                *case_index.write().unwrap() = 2;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            1 => {
                                t.end_awaiting(Some(
                                    temper_core::read_locked(&e).as_ref().unwrap().message(),
                                ));
                                *case_index.write().unwrap() = -1;
                            }
                            2 => {
                                if let Err(failure) = (|| {
                                    temper_core::read_locked(&awaited).as_ref().unwrap().get()?;
                                    test.assert(
                                        false,
                                        Arc::new(move || Ok(Arc::new("went on".to_string()))),
                                    );
                                    t.end_awaiting(None::<Arc<String>>);
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })() {
                                    *e.write().unwrap() = Some(failure.clone());
                                    *case_index.write().unwrap() = 1;
                                    continue;
                                }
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
        work.finish();
        test.soft_fail_to_hard();
        Ok(())
    }
}
