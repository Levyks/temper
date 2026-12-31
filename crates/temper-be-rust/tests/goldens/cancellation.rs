use std::sync::{Arc, OnceLock, RwLock};

pub(crate) fn init() -> temper_core::Result<()> {
    static INIT_ONCE: OnceLock<temper_core::Result<()>> = OnceLock::new();
    INIT_ONCE
        .get_or_init(|| {
            SOURCE
                .set(temper_std::cancellation::CancelSource::new())
                .unwrap_or_else(|_| panic!());
            TOKEN.set(source().token()).unwrap_or_else(|_| panic!());
            println!(
                "cancelled {}",
                temper_std::cancellation::CancelTokenTrait::is_cancelled(&token())
            );
            temper_std::cancellation::CancelTokenTrait::on_cancel(
                &token(),
                Arc::new(move || {
                    println!("one");
                }),
            );
            let gone = temper_std::cancellation::CancelTokenTrait::on_cancel(
                &token(),
                Arc::new(move || {
                    println!("not shown");
                }),
            );
            temper_std::cancellation::CancelTokenTrait::on_cancel(
                &token(),
                Arc::new(move || {
                    println!(
                        "three {}",
                        temper_std::cancellation::CancelTokenTrait::is_cancelled(&token())
                    );
                    temper_std::cancellation::CancelTokenTrait::on_cancel(
                        &token(),
                        Arc::new(move || {
                            println!("nested, at once");
                        }),
                    );
                }),
            );
            temper_std::cancellation::CancelRegistrationTrait::remove(&gone);
            temper_std::cancellation::CancelRegistrationTrait::remove(&gone);
            println!("{}", checked(token()));
            QUICK
                .set(temper_core::PromiseBuilder::new())
                .unwrap_or_else(|_| panic!());
            SLOW.set(temper_core::PromiseBuilder::new())
                .unwrap_or_else(|_| panic!());
            STUCK
                .set(temper_core::PromiseBuilder::new())
                .unwrap_or_else(|_| panic!());
            OTHER
                .set(temper_std::cancellation::CancelSource::new())
                .unwrap_or_else(|_| panic!());
            crate::support::run_async(Arc::new(move || {
                let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let t: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let awaited: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                    Arc::new(RwLock::new(None));
                let t2: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let awaited2: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                    Arc::new(RwLock::new(None));
                let t3: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let awaited3: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                    Arc::new(RwLock::new(None));
                temper_core::SafeGenerator::from_fn({
                    let case_index = case_index.clone();
                    let t = t.clone();
                    let awaited = awaited.clone();
                    let t2 = t2.clone();
                    let awaited2 = awaited2.clone();
                    let t3 = t3.clone();
                    let awaited3 = awaited3.clone();
                    Arc::new(move |generator: temper_core::SafeGenerator<()>| loop {
                        let case_index_local = temper_core::read_locked(&case_index);
                        *case_index.write().unwrap() = -1;
                        match case_index_local {
                            0 => {
                                *awaited.write().unwrap() =
                                    Some(temper_std::cancellation::cancellable(
                                        quick().promise(),
                                        other().token(),
                                    ));
                                *case_index.write().unwrap() = 3;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            1 => {
                                *t.write().unwrap() = -1;
                                *case_index.write().unwrap() = 2;
                            }
                            2 => {
                                println!("quick {}", temper_core::read_locked(&t));
                                *case_index.write().unwrap() = 6;
                            }
                            3 => {
                                if (|| {
                                    *t.write().unwrap() = temper_core::read_locked(&awaited)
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
                            4 => {
                                *t2.write().unwrap() = -1;
                                *case_index.write().unwrap() = 5;
                            }
                            5 => {
                                println!("stuck {}", temper_core::read_locked(&t2));
                                *case_index.write().unwrap() = 10;
                            }
                            6 => {
                                *awaited2.write().unwrap() =
                                    Some(temper_std::cancellation::cancellable(
                                        stuck().promise(),
                                        token(),
                                    ));
                                *case_index.write().unwrap() = 7;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited2).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            7 => {
                                if (|| {
                                    *t2.write().unwrap() = temper_core::read_locked(&awaited2)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    *case_index.write().unwrap() = 5;
                                    Ok::<_, temper_core::Error>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 4;
                                    };
                                }
                            }
                            8 => {
                                *t3.write().unwrap() = -1;
                                *case_index.write().unwrap() = 9;
                            }
                            9 => {
                                println!("slow {}", temper_core::read_locked(&t3));
                                return None;
                            }
                            10 => {
                                *awaited3.write().unwrap() =
                                    Some(temper_std::cancellation::cancellable(
                                        slow().promise(),
                                        token(),
                                    ));
                                *case_index.write().unwrap() = 11;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited3).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            11 => {
                                if (|| {
                                    *t3.write().unwrap() = temper_core::read_locked(&awaited3)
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
            }));
            crate::support::run_async(Arc::new(move || {
                let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let got: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let awaited: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                    Arc::new(RwLock::new(None));
                temper_core::SafeGenerator::from_fn({
                    let got = got.clone();
                    let case_index = case_index.clone();
                    let awaited = awaited.clone();
                    Arc::new(move |generator: temper_core::SafeGenerator<()>| loop {
                        let case_index_local = temper_core::read_locked(&case_index);
                        *case_index.write().unwrap() = -1;
                        match case_index_local {
                            0 => {
                                quick().complete(1);
                                *case_index.write().unwrap() = 3;
                            }
                            1 => {
                                *got.write().unwrap() = 0;
                                *case_index.write().unwrap() = 2;
                            }
                            2 => {
                                println!("got {}", temper_core::read_locked(&got));
                                source().cancel();
                                source().cancel();
                                println!("{}", checked(token()));
                                temper_std::cancellation::CancelTokenTrait::on_cancel(
                                    &token(),
                                    Arc::new(move || {
                                        println!("late, at once");
                                    }),
                                );
                                slow().complete(9);
                                stuck().complete(9);
                                return None;
                            }
                            3 => {
                                *awaited.write().unwrap() = Some(quick().promise());
                                *case_index.write().unwrap() = 4;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            4 => {
                                if (|| {
                                    *got.write().unwrap() = temper_core::read_locked(&awaited)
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
            }));
            Ok(())
        })
        .clone()
}

static SOURCE: OnceLock<temper_std::cancellation::CancelSource> = OnceLock::new();

pub(crate) fn source() -> temper_std::cancellation::CancelSource {
    crate::support::initialized(|| SOURCE.get()).clone()
}

static TOKEN: OnceLock<temper_std::cancellation::CancelToken> = OnceLock::new();

pub(crate) fn token() -> temper_std::cancellation::CancelToken {
    crate::support::initialized(|| TOKEN.get()).clone()
}

pub(crate) fn checked(token: temper_std::cancellation::CancelToken) -> Arc<String> {
    (|| {
        temper_std::cancellation::CancelTokenTrait::check(&token)?;
        Ok::<_, temper_core::Error>(Arc::new("goes on".to_string()))
    })()
    .unwrap_or_else(|_| Arc::new("stops".to_string()))
}

static QUICK: OnceLock<temper_core::PromiseBuilder<i32>> = OnceLock::new();

pub(crate) fn quick() -> temper_core::PromiseBuilder<i32> {
    crate::support::initialized(|| QUICK.get()).clone()
}

static SLOW: OnceLock<temper_core::PromiseBuilder<i32>> = OnceLock::new();

pub(crate) fn slow() -> temper_core::PromiseBuilder<i32> {
    crate::support::initialized(|| SLOW.get()).clone()
}

static STUCK: OnceLock<temper_core::PromiseBuilder<i32>> = OnceLock::new();

pub(crate) fn stuck() -> temper_core::PromiseBuilder<i32> {
    crate::support::initialized(|| STUCK.get()).clone()
}

static OTHER: OnceLock<temper_std::cancellation::CancelSource> = OnceLock::new();

pub(crate) fn other() -> temper_std::cancellation::CancelSource {
    crate::support::initialized(|| OTHER.get()).clone()
}
