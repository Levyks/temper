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
                let t4: Arc<RwLock<Arc<String>>> = Arc::new(RwLock::new(Arc::new(String::new())));
                let awaited4: Arc<RwLock<Option<temper_core::Promise<Arc<String>>>>> =
                    Arc::new(RwLock::new(None));
                let t5: Arc<RwLock<Arc<String>>> = Arc::new(RwLock::new(Arc::new(String::new())));
                let awaited5: Arc<RwLock<Option<temper_core::Promise<Arc<String>>>>> =
                    Arc::new(RwLock::new(None));
                temper_core::SafeGenerator::from_fn({
                    let case_index = case_index.clone();
                    let t = t.clone();
                    let awaited = awaited.clone();
                    let t2 = t2.clone();
                    let awaited2 = awaited2.clone();
                    let t3 = t3.clone();
                    let awaited3 = awaited3.clone();
                    let t4 = t4.clone();
                    let awaited4 = awaited4.clone();
                    let t5 = t5.clone();
                    let awaited5 = awaited5.clone();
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
                            8 => {
                                *t3.write().unwrap() = -1;
                                *case_index.write().unwrap() = 9;
                            }
                            9 => {
                                println!("slow {}", temper_core::read_locked(&t3));
                                *case_index.write().unwrap() = 14;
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
                            12 => {
                                *t4.write().unwrap() = Arc::new("?".to_string());
                                *case_index.write().unwrap() = 13;
                            }
                            13 => {
                                println!("{}", temper_core::read_locked(&t4));
                                *case_index.write().unwrap() = 18;
                            }
                            14 => {
                                *awaited4.write().unwrap() =
                                    Some(why(temper_std::cancellation::cancellable(
                                        slow().promise(),
                                        token(),
                                    )));
                                *case_index.write().unwrap() = 15;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited4).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            15 => {
                                if (|| {
                                    *t4.write().unwrap() = temper_core::read_locked(&awaited4)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 12;
                                        continue;
                                    };
                                }
                                *case_index.write().unwrap() = 13;
                            }
                            16 => {
                                *t5.write().unwrap() = Arc::new("?".to_string());
                                *case_index.write().unwrap() = 17;
                            }
                            17 => {
                                println!("{}", temper_core::read_locked(&t5));
                                return None;
                            }
                            18 => {
                                *awaited5.write().unwrap() = Some(why(
                                    temper_std::cancellation::cancellable(lost(), other().token()),
                                ));
                                *case_index.write().unwrap() = 19;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited5).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            19 => {
                                if (|| {
                                    *t5.write().unwrap() = temper_core::read_locked(&awaited5)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 16;
                                        continue;
                                    };
                                }
                                *case_index.write().unwrap() = 17;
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
        Ok::<_, temper_std::cancellation::Cancelled>(Arc::new("goes on".to_string()))
    })()
    .unwrap_or_else(|e| Arc::new(format!("stops: {}", e.message())))
}

#[derive(Clone, Debug)]
pub(crate) enum PortError {
    PortLost(PortLost),
}

temper_core::impl_failure_enum!(PortError, PortLost(PortLost));

struct PortLostStruct {
    port: i32,
    cause: temper_core::Cause,
}

#[derive(Clone)]
pub(crate) struct PortLost(Arc<PortLostStruct>);

impl PortLost {
    pub fn new(port: i32) -> PortLost {
        PortLost(Arc::new(PortLostStruct {
            port,
            cause: temper_core::Cause::new(),
        }))
    }

    pub fn message(&self) -> Arc<String> {
        Arc::new(format!("port lost (port: {})", self.0.port))
    }
}

temper_core::impl_failure!(PortLost, message, cause);

temper_core::impl_any_value_trait!(PortLost, [PortError]);

pub(crate) fn lost() -> temper_core::Promise<i32> {
    let done: temper_core::PromiseBuilder<i32> = temper_core::PromiseBuilder::new();
    crate::support::run_async({
        let done = done.clone();
        Arc::new(move || {
            let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            temper_core::SafeGenerator::from_fn({
                let done = done.clone();
                let case_index = case_index.clone();
                Arc::new(move |_generator: temper_core::SafeGenerator<()>| {
                    let case_index_local = temper_core::read_locked(&case_index);
                    *case_index.write().unwrap() = -1;
                    if case_index_local == 0 {
                        if let Err(e) = Err::<(), PortLost>(PortLost::new(3)) {
                            done.break_with(temper_core::failure::failure(e.clone()));
                        }
                        None
                    } else {
                        None
                    }
                })
            })
        })
    });
    done.promise()
}

pub(crate) fn why(p: temper_core::Promise<i32>) -> temper_core::Promise<Arc<String>> {
    let done: temper_core::PromiseBuilder<Arc<String>> = temper_core::PromiseBuilder::new();
    crate::support::run_async({
        let p = p.clone();
        let done = done.clone();
        Arc::new(move || {
            let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let value: Arc<RwLock<Arc<String>>> = Arc::new(RwLock::new(Arc::new(String::new())));
            let cause: Arc<RwLock<Option<Arc<dyn temper_core::Failure>>>> =
                Arc::new(RwLock::new(None));
            let e: Arc<RwLock<Option<temper_core::BrokenPromise>>> = Arc::new(RwLock::new(None));
            let t: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let awaited: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                Arc::new(RwLock::new(None));
            temper_core::SafeGenerator::from_fn({
                let p = p.clone();
                let done = done.clone();
                let value = value.clone();
                let e = e.clone();
                let cause = cause.clone();
                let case_index = case_index.clone();
                let t = t.clone();
                let awaited = awaited.clone();
                Arc::new(move |generator: temper_core::SafeGenerator<()>| loop {
                    let case_index_local = temper_core::read_locked(&case_index);
                    *case_index.write().unwrap() = -1;
                    match case_index_local {
                        0 => {
                            *awaited.write().unwrap() = Some(p.clone());
                            *case_index.write().unwrap() = 3;
                            crate::support::awake_upon(
                                temper_core::read_locked(&awaited).unwrap(),
                                generator.clone(),
                            );
                            return Some(());
                        }
                        1 => {
                            *value.write().unwrap() = {
                                *cause.write().unwrap() = temper_core::Failure::cause(
                                    temper_core::read_locked(&e).as_ref().unwrap(),
                                );
                                if temper_core::read_locked(&cause).is_some()
                                    && temper_core::is::<temper_std::cancellation::Cancelled>(
                                        temper_core::read_locked(&cause).unwrap(),
                                    )
                                {
                                    Arc::new("was cancelled".to_string())
                                } else if temper_core::read_locked(&cause).is_some()
                                    && temper_core::is::<PortLost>(
                                        temper_core::read_locked(&cause).unwrap(),
                                    )
                                {
                                    Arc::new(format!(
                                        "lost port {}",
                                        temper_core::cast::<PortLost>(
                                            temper_core::read_locked(&cause).unwrap(),
                                        )
                                        .unwrap()
                                        .0
                                        .port
                                    ))
                                } else {
                                    Arc::new("no reason".to_string())
                                }
                            };
                            *case_index.write().unwrap() = 2;
                        }
                        2 => {
                            done.complete(temper_core::read_locked(&value));
                            return None;
                        }
                        3 => {
                            if let Err(failure) = (|| {
                                *t.write().unwrap() =
                                    temper_core::read_locked(&awaited).as_ref().unwrap().get()?;
                                *value.write().unwrap() =
                                    Arc::new(format!("gave {}", temper_core::read_locked(&t)));
                                Ok::<_, temper_core::BrokenPromise>(())
                            })() {
                                *e.write().unwrap() = Some(failure.clone());
                                *case_index.write().unwrap() = 1;
                                continue;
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
    done.promise()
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
