use std::sync::{Arc, OnceLock, RwLock};

pub(crate) fn init() -> temper_core::Result<()> {
    static INIT_ONCE: OnceLock<temper_core::Result<()>> = OnceLock::new();
    INIT_ONCE
        .get_or_init(|| {
            DOUBLER.set(Doubler::new()).unwrap_or_else(|_| panic!());
            crate::support::run_async(Arc::new(move || {
                let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let checker: Arc<RwLock<Option<Checker>>> = Arc::new(RwLock::new(None));
                let kept: Arc<RwLock<Option<i32>>> = Arc::new(RwLock::new(None));
                let lost: Arc<RwLock<Option<i32>>> = Arc::new(RwLock::new(None));
                let gauge: Arc<RwLock<Option<Gauge>>> = Arc::new(RwLock::new(None));
                let filled: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let t: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let awaited: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                    Arc::new(RwLock::new(None));
                let t2: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let awaited2: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                    Arc::new(RwLock::new(None));
                let t3: Arc<RwLock<Arc<String>>> = Arc::new(RwLock::new(Arc::new(String::new())));
                let awaited3: Arc<RwLock<Option<temper_core::Promise<Arc<String>>>>> =
                    Arc::new(RwLock::new(None));
                let t4: Arc<RwLock<Arc<String>>> = Arc::new(RwLock::new(Arc::new(String::new())));
                let awaited4: Arc<RwLock<Option<temper_core::Promise<Arc<String>>>>> =
                    Arc::new(RwLock::new(None));
                let t5: Arc<RwLock<Arc<String>>> = Arc::new(RwLock::new(Arc::new(String::new())));
                let awaited5: Arc<RwLock<Option<temper_core::Promise<Arc<String>>>>> =
                    Arc::new(RwLock::new(None));
                let t6: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let awaited6: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                    Arc::new(RwLock::new(None));
                let t7: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let awaited7: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                    Arc::new(RwLock::new(None));
                let t8: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let awaited8: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                    Arc::new(RwLock::new(None));
                let t9: Arc<RwLock<Arc<String>>> = Arc::new(RwLock::new(Arc::new(String::new())));
                let awaited9: Arc<RwLock<Option<temper_core::Promise<Arc<String>>>>> =
                    Arc::new(RwLock::new(None));
                let t10: Arc<RwLock<Arc<String>>> = Arc::new(RwLock::new(Arc::new(String::new())));
                let awaited10: Arc<RwLock<Option<temper_core::Promise<Arc<String>>>>> =
                    Arc::new(RwLock::new(None));
                let t11: Arc<RwLock<Arc<String>>> = Arc::new(RwLock::new(Arc::new(String::new())));
                let awaited11: Arc<RwLock<Option<temper_core::Promise<Arc<String>>>>> =
                    Arc::new(RwLock::new(None));
                let t12: Arc<RwLock<Arc<String>>> = Arc::new(RwLock::new(Arc::new(String::new())));
                let awaited12: Arc<RwLock<Option<temper_core::Promise<Arc<String>>>>> =
                    Arc::new(RwLock::new(None));
                let t13: Arc<RwLock<Arc<String>>> = Arc::new(RwLock::new(Arc::new(String::new())));
                let awaited13: Arc<RwLock<Option<temper_core::Promise<Arc<String>>>>> =
                    Arc::new(RwLock::new(None));
                let t14: Arc<RwLock<Arc<String>>> = Arc::new(RwLock::new(Arc::new(String::new())));
                let awaited14: Arc<RwLock<Option<temper_core::Promise<Arc<String>>>>> =
                    Arc::new(RwLock::new(None));
                let t15: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let awaited15: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                    Arc::new(RwLock::new(None));
                let t16: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let awaited16: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                    Arc::new(RwLock::new(None));
                let t17: Arc<RwLock<Arc<String>>> = Arc::new(RwLock::new(Arc::new(String::new())));
                let awaited17: Arc<RwLock<Option<temper_core::Promise<Arc<String>>>>> =
                    Arc::new(RwLock::new(None));
                let t18: Arc<RwLock<Arc<String>>> = Arc::new(RwLock::new(Arc::new(String::new())));
                let awaited18: Arc<RwLock<Option<temper_core::Promise<Arc<String>>>>> =
                    Arc::new(RwLock::new(None));
                let t19: Arc<RwLock<Arc<String>>> = Arc::new(RwLock::new(Arc::new(String::new())));
                let awaited19: Arc<RwLock<Option<temper_core::Promise<Arc<String>>>>> =
                    Arc::new(RwLock::new(None));
                let t20: Arc<RwLock<Arc<String>>> = Arc::new(RwLock::new(Arc::new(String::new())));
                let awaited20: Arc<RwLock<Option<temper_core::Promise<Arc<String>>>>> =
                    Arc::new(RwLock::new(None));
                let t21: Arc<RwLock<Arc<String>>> = Arc::new(RwLock::new(Arc::new(String::new())));
                let awaited21: Arc<RwLock<Option<temper_core::Promise<Arc<String>>>>> =
                    Arc::new(RwLock::new(None));
                let t22: Arc<RwLock<Arc<String>>> = Arc::new(RwLock::new(Arc::new(String::new())));
                let awaited22: Arc<RwLock<Option<temper_core::Promise<Arc<String>>>>> =
                    Arc::new(RwLock::new(None));
                let t23: Arc<RwLock<Arc<String>>> = Arc::new(RwLock::new(Arc::new(String::new())));
                let awaited23: Arc<RwLock<Option<temper_core::Promise<Arc<String>>>>> =
                    Arc::new(RwLock::new(None));
                let t24: Arc<RwLock<Arc<String>>> = Arc::new(RwLock::new(Arc::new(String::new())));
                let awaited24: Arc<RwLock<Option<temper_core::Promise<Arc<String>>>>> =
                    Arc::new(RwLock::new(None));
                let t25: Arc<RwLock<Arc<String>>> = Arc::new(RwLock::new(Arc::new(String::new())));
                let awaited25: Arc<RwLock<Option<temper_core::Promise<Arc<String>>>>> =
                    Arc::new(RwLock::new(None));
                let t26: Arc<RwLock<Arc<String>>> = Arc::new(RwLock::new(Arc::new(String::new())));
                let awaited26: Arc<RwLock<Option<temper_core::Promise<Arc<String>>>>> =
                    Arc::new(RwLock::new(None));
                let awaited27: Arc<RwLock<Option<temper_core::Promise<Option<i32>>>>> =
                    Arc::new(RwLock::new(None));
                let awaited28: Arc<RwLock<Option<temper_core::Promise<Option<i32>>>>> =
                    Arc::new(RwLock::new(None));
                let awaited29: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                    Arc::new(RwLock::new(None));
                temper_core::SafeGenerator::from_fn({
                    let checker = checker.clone();
                    let kept = kept.clone();
                    let lost = lost.clone();
                    let gauge = gauge.clone();
                    let filled = filled.clone();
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
                    let t6 = t6.clone();
                    let awaited6 = awaited6.clone();
                    let t7 = t7.clone();
                    let awaited7 = awaited7.clone();
                    let t8 = t8.clone();
                    let awaited8 = awaited8.clone();
                    let t9 = t9.clone();
                    let awaited9 = awaited9.clone();
                    let t10 = t10.clone();
                    let awaited10 = awaited10.clone();
                    let t11 = t11.clone();
                    let awaited11 = awaited11.clone();
                    let t12 = t12.clone();
                    let awaited12 = awaited12.clone();
                    let t13 = t13.clone();
                    let awaited13 = awaited13.clone();
                    let t14 = t14.clone();
                    let awaited14 = awaited14.clone();
                    let t15 = t15.clone();
                    let awaited15 = awaited15.clone();
                    let t16 = t16.clone();
                    let awaited16 = awaited16.clone();
                    let t17 = t17.clone();
                    let awaited17 = awaited17.clone();
                    let t18 = t18.clone();
                    let awaited18 = awaited18.clone();
                    let t19 = t19.clone();
                    let awaited19 = awaited19.clone();
                    let t20 = t20.clone();
                    let awaited20 = awaited20.clone();
                    let t21 = t21.clone();
                    let awaited21 = awaited21.clone();
                    let t22 = t22.clone();
                    let awaited22 = awaited22.clone();
                    let t23 = t23.clone();
                    let awaited23 = awaited23.clone();
                    let t24 = t24.clone();
                    let awaited24 = awaited24.clone();
                    let t25 = t25.clone();
                    let awaited25 = awaited25.clone();
                    let t26 = t26.clone();
                    let awaited26 = awaited26.clone();
                    let awaited27 = awaited27.clone();
                    let awaited28 = awaited28.clone();
                    let awaited29 = awaited29.clone();
                    Arc::new(move |generator: temper_core::SafeGenerator<()>| loop {
                        let case_index_local = temper_core::read_locked(&case_index);
                        *case_index.write().unwrap() = -1;
                        match case_index_local {
                            0 => {
                                *awaited.write().unwrap() =
                                    Some(ask_twice(Port::new(doubler()), 3));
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
                                println!("twice {}", temper_core::read_locked(&t));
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
                                println!("fails {}", temper_core::read_locked(&t2));
                                *case_index.write().unwrap() = 10;
                            }
                            6 => {
                                *awaited2.write().unwrap() =
                                    Some(ask_twice(Port::new(doubler()), -3));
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
                                *t3.write().unwrap() = Arc::new("?".to_string());
                                *case_index.write().unwrap() = 9;
                            }
                            9 => {
                                println!("{}", temper_core::read_locked(&t3));
                                *case_index.write().unwrap() = 14;
                            }
                            10 => {
                                *awaited3.write().unwrap() =
                                    Some(describe(Port::new(doubler()), 0));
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
                                    Some(describe(Port::new(doubler()), 1));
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
                                *case_index.write().unwrap() = 22;
                            }
                            18 => {
                                *awaited5.write().unwrap() =
                                    Some(describe(Port::new(doubler()), -1));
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
                            20 => {
                                *t6.write().unwrap() = -1;
                                *case_index.write().unwrap() = 21;
                            }
                            21 => {
                                println!("asked {}", temper_core::read_locked(&t6));
                                *case_index.write().unwrap() = 26;
                            }
                            22 => {
                                *awaited6.write().unwrap() =
                                    Some(read(Source::new(Asked::new(5)), Port::new(doubler())));
                                *case_index.write().unwrap() = 23;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited6).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            23 => {
                                if (|| {
                                    *t6.write().unwrap() = temper_core::read_locked(&awaited6)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 20;
                                        continue;
                                    };
                                }
                                *case_index.write().unwrap() = 21;
                            }
                            24 => {
                                *t7.write().unwrap() = -1;
                                *case_index.write().unwrap() = 25;
                            }
                            25 => {
                                println!("fixed {}", temper_core::read_locked(&t7));
                                *case_index.write().unwrap() = 30;
                            }
                            26 => {
                                *awaited7.write().unwrap() =
                                    Some(read(Source::new(Fixed::new(5)), Port::new(doubler())));
                                *case_index.write().unwrap() = 27;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited7).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            27 => {
                                if (|| {
                                    *t7.write().unwrap() = temper_core::read_locked(&awaited7)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 24;
                                        continue;
                                    };
                                }
                                *case_index.write().unwrap() = 25;
                            }
                            28 => {
                                *t8.write().unwrap() = -1;
                                *case_index.write().unwrap() = 29;
                            }
                            29 => {
                                println!("total {}", temper_core::read_locked(&t8));
                                *case_index.write().unwrap() = 34;
                            }
                            30 => {
                                *awaited8.write().unwrap() = Some(total(Port::new(doubler())));
                                *case_index.write().unwrap() = 31;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited8).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            31 => {
                                if (|| {
                                    *t8.write().unwrap() = temper_core::read_locked(&awaited8)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 28;
                                        continue;
                                    };
                                }
                                *case_index.write().unwrap() = 29;
                            }
                            32 => {
                                *t9.write().unwrap() = Arc::new("?".to_string());
                                *case_index.write().unwrap() = 33;
                            }
                            33 => {
                                println!("{}", temper_core::read_locked(&t9));
                                println!("calls {}", doubler().calls());
                                *case_index.write().unwrap() = 38;
                            }
                            34 => {
                                *awaited9.write().unwrap() =
                                    Some(later(Arc::new("later".to_string())));
                                *case_index.write().unwrap() = 35;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited9).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            35 => {
                                if (|| {
                                    *t9.write().unwrap() = temper_core::read_locked(&awaited9)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 32;
                                        continue;
                                    };
                                }
                                *case_index.write().unwrap() = 33;
                            }
                            36 => {
                                *t10.write().unwrap() = Arc::new("?".to_string());
                                *case_index.write().unwrap() = 37;
                            }
                            37 => {
                                println!("{}", temper_core::read_locked(&t10));
                                *case_index.write().unwrap() = 42;
                            }
                            38 => {
                                *awaited10.write().unwrap() = Some(explain(doubler().ask(4)));
                                *case_index.write().unwrap() = 39;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited10).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            39 => {
                                if (|| {
                                    *t10.write().unwrap() = temper_core::read_locked(&awaited10)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 36;
                                        continue;
                                    };
                                }
                                *case_index.write().unwrap() = 37;
                            }
                            40 => {
                                *t11.write().unwrap() = Arc::new("?".to_string());
                                *case_index.write().unwrap() = 41;
                            }
                            41 => {
                                println!("{}", temper_core::read_locked(&t11));
                                *case_index.write().unwrap() = 46;
                            }
                            42 => {
                                *awaited11.write().unwrap() =
                                    Some(explain(deep(Port::new(doubler()))));
                                *case_index.write().unwrap() = 43;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited11).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            43 => {
                                if (|| {
                                    *t11.write().unwrap() = temper_core::read_locked(&awaited11)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 40;
                                        continue;
                                    };
                                }
                                *case_index.write().unwrap() = 41;
                            }
                            44 => {
                                *t12.write().unwrap() = Arc::new("?".to_string());
                                *case_index.write().unwrap() = 45;
                            }
                            45 => {
                                println!("{}", temper_core::read_locked(&t12));
                                *case_index.write().unwrap() = 50;
                            }
                            46 => {
                                *awaited12.write().unwrap() = Some(explain(halved(-5)));
                                *case_index.write().unwrap() = 47;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited12).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            47 => {
                                if (|| {
                                    *t12.write().unwrap() = temper_core::read_locked(&awaited12)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 44;
                                        continue;
                                    };
                                }
                                *case_index.write().unwrap() = 45;
                            }
                            48 => {
                                *t13.write().unwrap() = Arc::new("?".to_string());
                                *case_index.write().unwrap() = 49;
                            }
                            49 => {
                                println!("{}", temper_core::read_locked(&t13));
                                *case_index.write().unwrap() = 54;
                            }
                            50 => {
                                *awaited13.write().unwrap() = Some(explain(broken()));
                                *case_index.write().unwrap() = 51;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited13).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            51 => {
                                if (|| {
                                    *t13.write().unwrap() = temper_core::read_locked(&awaited13)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 48;
                                        continue;
                                    };
                                }
                                *case_index.write().unwrap() = 49;
                            }
                            52 => {
                                *t14.write().unwrap() = Arc::new("?".to_string());
                                *case_index.write().unwrap() = 53;
                            }
                            53 => {
                                println!("{}", temper_core::read_locked(&t14));
                                *case_index.write().unwrap() = 58;
                            }
                            54 => {
                                *awaited14.write().unwrap() = Some(explain(through()));
                                *case_index.write().unwrap() = 55;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited14).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            55 => {
                                if (|| {
                                    *t14.write().unwrap() = temper_core::read_locked(&awaited14)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 52;
                                        continue;
                                    };
                                }
                                *case_index.write().unwrap() = 53;
                            }
                            56 => {
                                *t15.write().unwrap() = 0;
                                *case_index.write().unwrap() = 57;
                            }
                            57 => {
                                println!("found {}", temper_core::read_locked(&t15));
                                *case_index.write().unwrap() = 62;
                            }
                            58 => {
                                *awaited15.write().unwrap() = Some(found(Port::new(doubler()), 4));
                                *case_index.write().unwrap() = 59;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited15).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            59 => {
                                if (|| {
                                    *t15.write().unwrap() = temper_core::read_locked(&awaited15)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 56;
                                        continue;
                                    };
                                }
                                *case_index.write().unwrap() = 57;
                            }
                            60 => {
                                *t16.write().unwrap() = 0;
                                *case_index.write().unwrap() = 61;
                            }
                            61 => {
                                println!("found {}", temper_core::read_locked(&t16));
                                *case_index.write().unwrap() = 66;
                            }
                            62 => {
                                *awaited16.write().unwrap() = Some(found(Port::new(doubler()), 5));
                                *case_index.write().unwrap() = 63;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited16).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            63 => {
                                if (|| {
                                    *t16.write().unwrap() = temper_core::read_locked(&awaited16)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 60;
                                        continue;
                                    };
                                }
                                *case_index.write().unwrap() = 61;
                            }
                            64 => {
                                *t17.write().unwrap() = Arc::new("?".to_string());
                                *case_index.write().unwrap() = 65;
                            }
                            65 => {
                                println!("{}", temper_core::read_locked(&t17));
                                *case_index.write().unwrap() = 70;
                            }
                            66 => {
                                *awaited17.write().unwrap() =
                                    Some(sorted(Source::new(Fixed::new(9)), Port::new(doubler())));
                                *case_index.write().unwrap() = 67;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited17).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            67 => {
                                if (|| {
                                    *t17.write().unwrap() = temper_core::read_locked(&awaited17)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 64;
                                        continue;
                                    };
                                }
                                *case_index.write().unwrap() = 65;
                            }
                            68 => {
                                *t18.write().unwrap() = Arc::new("?".to_string());
                                *case_index.write().unwrap() = 69;
                            }
                            69 => {
                                println!("{}", temper_core::read_locked(&t18));
                                *case_index.write().unwrap() = 74;
                            }
                            70 => {
                                *awaited18.write().unwrap() =
                                    Some(sorted(Source::new(Fixed::new(1)), Port::new(doubler())));
                                *case_index.write().unwrap() = 71;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited18).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            71 => {
                                if (|| {
                                    *t18.write().unwrap() = temper_core::read_locked(&awaited18)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 68;
                                        continue;
                                    };
                                }
                                *case_index.write().unwrap() = 69;
                            }
                            72 => {
                                *t19.write().unwrap() = Arc::new("?".to_string());
                                *case_index.write().unwrap() = 73;
                            }
                            73 => {
                                println!("{}", temper_core::read_locked(&t19));
                                *case_index.write().unwrap() = 78;
                            }
                            74 => {
                                *awaited19.write().unwrap() =
                                    Some(sorted(Source::new(Asked::new(3)), Port::new(doubler())));
                                *case_index.write().unwrap() = 75;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited19).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            75 => {
                                if (|| {
                                    *t19.write().unwrap() = temper_core::read_locked(&awaited19)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 72;
                                        continue;
                                    };
                                }
                                *case_index.write().unwrap() = 73;
                            }
                            76 => {
                                *t20.write().unwrap() = Arc::new("?".to_string());
                                *case_index.write().unwrap() = 77;
                            }
                            77 => {
                                println!("{}", temper_core::read_locked(&t20));
                                *checker.write().unwrap() =
                                    Some(Checker::new(Port::new(doubler())));
                                *case_index.write().unwrap() = 82;
                            }
                            78 => {
                                *awaited20.write().unwrap() =
                                    Some(sorted(Source::new(Asked::new(-3)), Port::new(doubler())));
                                *case_index.write().unwrap() = 79;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited20).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            79 => {
                                if (|| {
                                    *t20.write().unwrap() = temper_core::read_locked(&awaited20)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 76;
                                        continue;
                                    };
                                }
                                *case_index.write().unwrap() = 77;
                            }
                            80 => {
                                *t21.write().unwrap() = Arc::new("?".to_string());
                                *case_index.write().unwrap() = 81;
                            }
                            81 => {
                                println!("{}", temper_core::read_locked(&t21));
                                *case_index.write().unwrap() = 86;
                            }
                            82 => {
                                *awaited21.write().unwrap() = Some(explain(
                                    temper_core::read_locked(&checker)
                                        .as_ref()
                                        .unwrap()
                                        .check(4),
                                ));
                                *case_index.write().unwrap() = 83;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited21).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            83 => {
                                if (|| {
                                    *t21.write().unwrap() = temper_core::read_locked(&awaited21)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 80;
                                        continue;
                                    };
                                }
                                *case_index.write().unwrap() = 81;
                            }
                            84 => {
                                *t22.write().unwrap() = Arc::new("?".to_string());
                                *case_index.write().unwrap() = 85;
                            }
                            85 => {
                                println!("{}", temper_core::read_locked(&t22));
                                *case_index.write().unwrap() = 90;
                            }
                            86 => {
                                *awaited22.write().unwrap() = Some(explain(
                                    temper_core::read_locked(&checker)
                                        .as_ref()
                                        .unwrap()
                                        .check(50),
                                ));
                                *case_index.write().unwrap() = 87;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited22).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            87 => {
                                if (|| {
                                    *t22.write().unwrap() = temper_core::read_locked(&awaited22)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 84;
                                        continue;
                                    };
                                }
                                *case_index.write().unwrap() = 85;
                            }
                            88 => {
                                *t23.write().unwrap() = Arc::new("?".to_string());
                                *case_index.write().unwrap() = 89;
                            }
                            89 => {
                                println!("{}", temper_core::read_locked(&t23));
                                *case_index.write().unwrap() = 94;
                            }
                            90 => {
                                *awaited23.write().unwrap() = Some(explain(
                                    temper_core::read_locked(&checker)
                                        .as_ref()
                                        .unwrap()
                                        .check(99),
                                ));
                                *case_index.write().unwrap() = 91;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited23).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            91 => {
                                if (|| {
                                    *t23.write().unwrap() = temper_core::read_locked(&awaited23)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 88;
                                        continue;
                                    };
                                }
                                *case_index.write().unwrap() = 89;
                            }
                            92 => {
                                *t24.write().unwrap() = Arc::new("?".to_string());
                                *case_index.write().unwrap() = 93;
                            }
                            93 => {
                                println!("{}", temper_core::read_locked(&t24));
                                *case_index.write().unwrap() = 98;
                            }
                            94 => {
                                *awaited24.write().unwrap() = Some(tried(Port::new(doubler()), 5));
                                *case_index.write().unwrap() = 95;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited24).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            95 => {
                                if (|| {
                                    *t24.write().unwrap() = temper_core::read_locked(&awaited24)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 92;
                                        continue;
                                    };
                                }
                                *case_index.write().unwrap() = 93;
                            }
                            96 => {
                                *t25.write().unwrap() = Arc::new("?".to_string());
                                *case_index.write().unwrap() = 97;
                            }
                            97 => {
                                println!("{}", temper_core::read_locked(&t25));
                                *case_index.write().unwrap() = 102;
                            }
                            98 => {
                                *awaited25.write().unwrap() = Some(tried(Port::new(doubler()), 1));
                                *case_index.write().unwrap() = 99;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited25).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            99 => {
                                if (|| {
                                    *t25.write().unwrap() = temper_core::read_locked(&awaited25)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 96;
                                        continue;
                                    };
                                }
                                *case_index.write().unwrap() = 97;
                            }
                            100 => {
                                *t26.write().unwrap() = Arc::new("?".to_string());
                                *case_index.write().unwrap() = 101;
                            }
                            101 => {
                                println!("{}", temper_core::read_locked(&t26));
                                *case_index.write().unwrap() = 106;
                            }
                            102 => {
                                *awaited26.write().unwrap() = Some(tried(Port::new(doubler()), -1));
                                *case_index.write().unwrap() = 103;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited26).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            103 => {
                                if (|| {
                                    *t26.write().unwrap() = temper_core::read_locked(&awaited26)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 100;
                                        continue;
                                    };
                                }
                                *case_index.write().unwrap() = 101;
                            }
                            104 => {
                                *kept.write().unwrap() = None;
                                *case_index.write().unwrap() = 105;
                            }
                            105 => {
                                *awaited28.write().unwrap() = Some(noted(Port::new(doubler()), -3));
                                *case_index.write().unwrap() = 110;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited28).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            106 => {
                                *awaited27.write().unwrap() = Some(noted(Port::new(doubler()), 3));
                                *case_index.write().unwrap() = 107;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited27).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            107 => {
                                if (|| {
                                    *kept.write().unwrap() = temper_core::read_locked(&awaited27)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 104;
                                        continue;
                                    };
                                }
                                *case_index.write().unwrap() = 105;
                            }
                            108 => {
                                *lost.write().unwrap() = None;
                                *case_index.write().unwrap() = 109;
                            }
                            109 => {
                                println!(
                                    "{} {}",
                                    if temper_core::read_locked(&kept).is_none() {
                                        0i32
                                    } else {
                                        temper_core::read_locked(&kept).unwrap()
                                    },
                                    if temper_core::read_locked(&lost).is_none() {
                                        0i32
                                    } else {
                                        temper_core::read_locked(&lost).unwrap()
                                    }
                                );
                                println!("over {}", first_over(20));
                                println!(
                                    "sure {} {}",
                                    temper_core::ListedTrait::len(
                                        &sure(2).unwrap_or_else(|_| Arc::new(vec![])),
                                    ),
                                    temper_core::ListedTrait::len(
                                        &sure(-2).unwrap_or_else(|_| Arc::new(vec![])),
                                    )
                                );
                                *gauge.write().unwrap() = Some(Gauge::new(0));
                                *case_index.write().unwrap() = 113;
                            }
                            110 => {
                                if (|| {
                                    *lost.write().unwrap() = temper_core::read_locked(&awaited28)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 108;
                                        continue;
                                    };
                                }
                                *case_index.write().unwrap() = 109;
                            }
                            111 => {
                                *filled.write().unwrap() = 0;
                                *case_index.write().unwrap() = 112;
                            }
                            112 => {
                                println!(
                                    "gauge {} {}",
                                    temper_core::read_locked(&gauge).as_ref().unwrap().level(),
                                    temper_core::read_locked(&filled)
                                );
                                return None;
                            }
                            113 => {
                                *awaited29.write().unwrap() = Some(
                                    temper_core::read_locked(&gauge)
                                        .as_ref()
                                        .unwrap()
                                        .fill(Port::new(doubler()), 6),
                                );
                                *case_index.write().unwrap() = 114;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited29).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            114 => {
                                if (|| {
                                    *filled.write().unwrap() = temper_core::read_locked(&awaited29)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })()
                                .is_err()
                                {
                                    {
                                        *case_index.write().unwrap() = 111;
                                        continue;
                                    };
                                }
                                *case_index.write().unwrap() = 112;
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

pub trait PortTrait: temper_core::AsAnyValue + temper_core::AnyValueTrait + Send + Sync {
    fn clone_boxed(&self) -> Port;

    fn ask(&self, n: i32) -> temper_core::Promise<i32>;
}

#[derive(Clone)]
pub struct Port(Arc<dyn PortTrait>);

impl Port {
    pub fn new(selfish: impl PortTrait + 'static) -> Port {
        Port(Arc::new(selfish))
    }
}

impl PortTrait for Port {
    fn clone_boxed(&self) -> Port {
        PortTrait::clone_boxed(&*self.0)
    }

    fn ask(&self, n: i32) -> temper_core::Promise<i32> {
        PortTrait::ask(&*self.0, n)
    }
}

temper_core::impl_any_value_trait_for_interface!(Port);

impl std::ops::Deref for Port {
    type Target = dyn PortTrait;

    fn deref(&self) -> &Self::Target {
        &*self.0
    }
}

#[derive(Clone, Debug)]
#[non_exhaustive]
pub enum AskError {
    Negative(Negative),
}

temper_core::impl_failure_enum!(AskError, Negative(Negative));

struct NegativeStruct {
    n: i32,
    cause: temper_core::Cause,
}

#[derive(Clone)]
pub struct Negative(Arc<NegativeStruct>);

impl Negative {
    pub fn new(n: i32) -> Negative {
        Negative(Arc::new(NegativeStruct {
            n,
            cause: temper_core::Cause::new(),
        }))
    }

    pub fn message(&self) -> Arc<String> {
        Arc::new(format!("negative (n: {})", self.0.n))
    }

    pub fn n(&self) -> i32 {
        self.0.n
    }
}

temper_core::impl_failure!(Negative, message, cause);

temper_core::impl_any_value_trait!(Negative, [AskError]);

struct DoublerStruct {
    calls: RwLock<i32>,
}

#[derive(Clone)]
pub struct Doubler(Arc<DoublerStruct>);

impl Doubler {
    #[allow(clippy::new_without_default)]
    pub fn new() -> Doubler {
        Doubler(Arc::new(DoublerStruct {
            calls: RwLock::new(0),
        }))
    }

    pub fn ask(&self, n: i32) -> temper_core::Promise<i32> {
        let done: temper_core::PromiseBuilder<i32> = temper_core::PromiseBuilder::new();
        crate::support::run_async({
            let done = done.clone();
            let this = self.clone();
            Arc::new(move || {
                let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let value: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                temper_core::SafeGenerator::from_fn({
                    let done = done.clone();
                    let value = value.clone();
                    let case_index = case_index.clone();
                    let this = this.clone();
                    Arc::new(move |_generator: temper_core::SafeGenerator<()>| {
                        let case_index_local = temper_core::read_locked(&case_index);
                        *case_index.write().unwrap() = -1;
                        if case_index_local == 0 {
                            if let Err(e) = (|| {
                                *value.write().unwrap() = {
                                    {
                                        let mut calls = this.0.calls.write().unwrap();
                                        *calls = (*calls).wrapping_add(1);
                                    }
                                    if n < 0 {
                                        return Err(Negative::new(n));
                                    }
                                    n.wrapping_mul(2)
                                };
                                done.complete(temper_core::read_locked(&value));
                                Ok::<_, Negative>(())
                            })() {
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

    pub fn calls(&self) -> i32 {
        *self.0.calls.read().unwrap()
    }

    pub fn set_calls(&self, value: i32) {
        *self.0.calls.write().unwrap() = value;
    }
}

impl PortTrait for Doubler {
    fn clone_boxed(&self) -> Port {
        Port::new(self.clone())
    }

    fn ask(&self, n: i32) -> temper_core::Promise<i32> {
        self.ask(n)
    }
}

temper_core::impl_any_value_trait!(Doubler, [Port]);

struct GaugeStruct {
    level: RwLock<i32>,
}

#[derive(Clone)]
pub struct Gauge(Arc<GaugeStruct>);

impl Gauge {
    pub fn new(level: i32) -> Gauge {
        Gauge(Arc::new(GaugeStruct {
            level: RwLock::new(level),
        }))
    }

    pub fn fill(&self, port: Port, n: i32) -> temper_core::Promise<i32> {
        let done: temper_core::PromiseBuilder<i32> = temper_core::PromiseBuilder::new();
        crate::support::run_async({
            let port = port.clone();
            let done = done.clone();
            let this = self.clone();
            Arc::new(move || {
                let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let value: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let e: Arc<RwLock<Option<temper_core::BrokenPromise>>> =
                    Arc::new(RwLock::new(None));
                let t: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let awaited: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                    Arc::new(RwLock::new(None));
                temper_core::SafeGenerator::from_fn({
                    let port = port.clone();
                    let done = done.clone();
                    let value = value.clone();
                    let e = e.clone();
                    let case_index = case_index.clone();
                    let t = t.clone();
                    let awaited = awaited.clone();
                    let this = this.clone();
                    Arc::new(move |generator: temper_core::SafeGenerator<()>| loop {
                        let case_index_local = temper_core::read_locked(&case_index);
                        *case_index.write().unwrap() = -1;
                        match case_index_local {
                            0 => {
                                *awaited.write().unwrap() = Some(port.ask(n));
                                *case_index.write().unwrap() = 2;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            1 => {
                                done.break_with(temper_core::failure::failure(
                                    temper_core::read_locked(&e).unwrap(),
                                ));
                                *case_index.write().unwrap() = -1;
                            }
                            2 => {
                                if let Err(failure) = (|| {
                                    *t.write().unwrap() = temper_core::read_locked(&awaited)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    *this.0.level.write().unwrap() = temper_core::read_locked(&t);
                                    *value.write().unwrap() = this.level();
                                    done.complete(temper_core::read_locked(&value));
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
        done.promise()
    }

    pub fn level(&self) -> i32 {
        *self.0.level.read().unwrap()
    }

    pub fn set_level(&self, value: i32) {
        *self.0.level.write().unwrap() = value;
    }
}

temper_core::impl_any_value_trait!(Gauge, []);

pub fn ask_twice(port: Port, n: i32) -> temper_core::Promise<i32> {
    let done: temper_core::PromiseBuilder<i32> = temper_core::PromiseBuilder::new();
    crate::support::run_async({
        let port = port.clone();
        let done = done.clone();
        Arc::new(move || {
            let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let value: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let first: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let e: Arc<RwLock<Option<temper_core::BrokenPromise>>> = Arc::new(RwLock::new(None));
            let awaited: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                Arc::new(RwLock::new(None));
            let awaited2: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                Arc::new(RwLock::new(None));
            temper_core::SafeGenerator::from_fn({
                let port = port.clone();
                let done = done.clone();
                let value = value.clone();
                let first = first.clone();
                let e = e.clone();
                let case_index = case_index.clone();
                let awaited = awaited.clone();
                let awaited2 = awaited2.clone();
                Arc::new(move |generator: temper_core::SafeGenerator<()>| loop {
                    let case_index_local = temper_core::read_locked(&case_index);
                    *case_index.write().unwrap() = -1;
                    match case_index_local {
                        0 => {
                            *awaited.write().unwrap() = Some(port.ask(n));
                            *case_index.write().unwrap() = 2;
                            crate::support::awake_upon(
                                temper_core::read_locked(&awaited).unwrap(),
                                generator.clone(),
                            );
                            return Some(());
                        }
                        1 => {
                            done.break_with(temper_core::failure::failure(
                                temper_core::read_locked(&e).unwrap(),
                            ));
                            *case_index.write().unwrap() = -1;
                        }
                        2 => {
                            if let Err(failure) = (|| {
                                *first.write().unwrap() =
                                    temper_core::read_locked(&awaited).as_ref().unwrap().get()?;
                                *awaited2.write().unwrap() =
                                    Some(port.ask(temper_core::read_locked(&first)));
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
                                *value.write().unwrap() = temper_core::read_locked(&awaited2)
                                    .as_ref()
                                    .unwrap()
                                    .get()?;
                                done.complete(temper_core::read_locked(&value));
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
    done.promise()
}

pub(crate) fn describe(port: Port, n: i32) -> temper_core::Promise<Arc<String>> {
    let done: temper_core::PromiseBuilder<Arc<String>> = temper_core::PromiseBuilder::new();
    crate::support::run_async({
        let port = port.clone();
        let done = done.clone();
        Arc::new(move || {
            let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let r: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let awaited: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                Arc::new(RwLock::new(None));
            temper_core::SafeGenerator::from_fn({
                let port = port.clone();
                let done = done.clone();
                let r = r.clone();
                let case_index = case_index.clone();
                let awaited = awaited.clone();
                Arc::new(move |generator: temper_core::SafeGenerator<()>| loop {
                    let case_index_local = temper_core::read_locked(&case_index);
                    *case_index.write().unwrap() = -1;
                    match case_index_local {
                        0 => {
                            if n == 0 {
                                done.complete(Arc::new("zero".to_string()));
                                return None;
                            }
                            *case_index.write().unwrap() = 3;
                        }
                        1 => {
                            *r.write().unwrap() = -1;
                            *case_index.write().unwrap() = 2;
                        }
                        2 => {
                            if temper_core::read_locked(&r) < 0 {
                                done.complete(Arc::new("failed".to_string()));
                                return None;
                            } else {
                                done.complete(Arc::new(format!(
                                    "got {}",
                                    temper_core::read_locked(&r)
                                )));
                                return None;
                            }
                        }
                        3 => {
                            *awaited.write().unwrap() = Some(port.ask(n));
                            *case_index.write().unwrap() = 4;
                            crate::support::awake_upon(
                                temper_core::read_locked(&awaited).unwrap(),
                                generator.clone(),
                            );
                            return Some(());
                        }
                        4 => {
                            if (|| {
                                *r.write().unwrap() =
                                    temper_core::read_locked(&awaited).as_ref().unwrap().get()?;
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
    done.promise()
}

pub(crate) trait SourceTrait:
    temper_core::AsAnyValue + temper_core::AnyValueTrait + Send + Sync
{
    #[allow(dead_code)]
    fn clone_boxed(&self) -> Source;
}

#[derive(Clone)]
pub(crate) struct Source(Arc<dyn SourceTrait>);

impl Source {
    pub fn new(selfish: impl SourceTrait + 'static) -> Source {
        Source(Arc::new(selfish))
    }
}

impl SourceTrait for Source {
    fn clone_boxed(&self) -> Source {
        SourceTrait::clone_boxed(&*self.0)
    }
}

temper_core::impl_any_value_trait_for_interface!(Source);

impl std::ops::Deref for Source {
    type Target = dyn SourceTrait;

    fn deref(&self) -> &Self::Target {
        &*self.0
    }
}

struct FixedStruct {
    n: i32,
}

#[derive(Clone)]
pub(crate) struct Fixed(Arc<FixedStruct>);

impl Fixed {
    pub fn new(n: i32) -> Fixed {
        Fixed(Arc::new(FixedStruct { n }))
    }
}

impl SourceTrait for Fixed {
    fn clone_boxed(&self) -> Source {
        Source::new(self.clone())
    }
}

temper_core::impl_any_value_trait!(Fixed, [Source]);

struct AskedStruct {
    n: i32,
}

#[derive(Clone)]
pub(crate) struct Asked(Arc<AskedStruct>);

impl Asked {
    pub fn new(n: i32) -> Asked {
        Asked(Arc::new(AskedStruct { n }))
    }
}

impl SourceTrait for Asked {
    fn clone_boxed(&self) -> Source {
        Source::new(self.clone())
    }
}

temper_core::impl_any_value_trait!(Asked, [Source]);

pub(crate) fn read(source: Source, port: Port) -> temper_core::Promise<i32> {
    let done: temper_core::PromiseBuilder<i32> = temper_core::PromiseBuilder::new();
    crate::support::run_async({
        let source = source.clone();
        let port = port.clone();
        let done = done.clone();
        Arc::new(move || {
            let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let value: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let e: Arc<RwLock<Option<temper_core::BrokenPromise>>> = Arc::new(RwLock::new(None));
            let t: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let awaited: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                Arc::new(RwLock::new(None));
            temper_core::SafeGenerator::from_fn({
                let source = source.clone();
                let port = port.clone();
                let done = done.clone();
                let value = value.clone();
                let e = e.clone();
                let case_index = case_index.clone();
                let t = t.clone();
                let awaited = awaited.clone();
                Arc::new(move |generator: temper_core::SafeGenerator<()>| loop {
                    let case_index_local = temper_core::read_locked(&case_index);
                    *case_index.write().unwrap() = -1;
                    match case_index_local {
                        0 => {
                            if temper_core::is::<Asked>(source.clone()) {
                                *case_index.write().unwrap() = 2;
                            } else {
                                *case_index.write().unwrap() = 4;
                            }
                        }
                        1 => {
                            done.break_with(temper_core::failure::failure(
                                temper_core::read_locked(&e).unwrap(),
                            ));
                            *case_index.write().unwrap() = -1;
                        }
                        2 => {
                            *awaited.write().unwrap() = Some(
                                port.ask(temper_core::cast::<Asked>(source.clone()).unwrap().0.n),
                            );
                            *case_index.write().unwrap() = 5;
                            crate::support::awake_upon(
                                temper_core::read_locked(&awaited).unwrap(),
                                generator.clone(),
                            );
                            return Some(());
                        }
                        3 => {
                            done.complete(temper_core::read_locked(&value));
                            *case_index.write().unwrap() = -1;
                        }
                        4 => {
                            *value.write().unwrap() = if temper_core::is::<Fixed>(source.clone()) {
                                temper_core::cast::<Fixed>(source.clone()).unwrap().0.n
                            } else {
                                panic!()
                            };
                            *case_index.write().unwrap() = 3;
                        }
                        5 => {
                            if let Err(failure) = (|| {
                                *t.write().unwrap() =
                                    temper_core::read_locked(&awaited).as_ref().unwrap().get()?;
                                done.complete(temper_core::read_locked(&t));
                                Ok::<_, temper_core::BrokenPromise>(())
                            })() {
                                *e.write().unwrap() = Some(failure.clone());
                                *case_index.write().unwrap() = 1;
                                continue;
                            }
                            return None;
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

pub(crate) fn half(n: i32) -> Result<i32, Negative> {
    if n < 0 {
        return Err(Negative::new(n));
    }
    Ok(n.wrapping_div(2))
}

pub(crate) fn sorted(source: Source, port: Port) -> temper_core::Promise<Arc<String>> {
    let done: temper_core::PromiseBuilder<Arc<String>> = temper_core::PromiseBuilder::new();
    crate::support::run_async({
        let source = source.clone();
        let port = port.clone();
        let done = done.clone();
        Arc::new(move || {
            let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let value: Arc<RwLock<Arc<String>>> = Arc::new(RwLock::new(Arc::new(String::new())));
            let first: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let n: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let e: Arc<RwLock<Option<Arc<dyn temper_core::Failure>>>> = Arc::new(RwLock::new(None));
            let awaited: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                Arc::new(RwLock::new(None));
            temper_core::SafeGenerator::from_fn({
                let source = source.clone();
                let port = port.clone();
                let done = done.clone();
                let value = value.clone();
                let first = first.clone();
                let n = n.clone();
                let e = e.clone();
                let case_index = case_index.clone();
                let awaited = awaited.clone();
                Arc::new(
                    move |generator: temper_core::SafeGenerator<()>| 'outer: loop {
                        let case_index_local = temper_core::read_locked(&case_index);
                        *case_index.write().unwrap() = -1;
                        match case_index_local {
                            0 => {
                                *awaited.write().unwrap() = Some(port.ask(1));
                                *case_index.write().unwrap() = 2;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            1 => {
                                done.break_with(temper_core::read_locked(&e).unwrap());
                                *case_index.write().unwrap() = -1;
                            }
                            2 => {
                                'ok: {
                                    let failure: Arc<dyn temper_core::Failure>;
                                    'catch: {
                                        *first.write().unwrap() =
                                            match temper_core::read_locked(&awaited)
                                                .as_ref()
                                                .unwrap()
                                                .get()
                                            {
                                                Ok(v) => v,
                                                Err(failure3) => {
                                                    failure = Into::into(failure3);
                                                    break 'catch;
                                                }
                                            };
                                        *value.write().unwrap() =
                                            if temper_core::is::<Fixed>(source.clone()) {
                                                *n.write().unwrap() =
                                                    temper_core::cast::<Fixed>(source.clone())
                                                        .unwrap()
                                                        .0
                                                        .n;
                                                if temper_core::read_locked(&n)
                                                    > temper_core::read_locked(&first)
                                                {
                                                    done.complete(Arc::new("high".to_string()));
                                                    return None;
                                                }
                                                Arc::new(format!(
                                                    "low {}",
                                                    temper_core::read_locked(&n)
                                                ))
                                            } else if temper_core::is::<Asked>(source.clone()) {
                                                Arc::new(format!(
                                                    "half {}",
                                                    match half(
                                                        temper_core::cast::<Asked>(source.clone())
                                                            .unwrap()
                                                            .0
                                                            .n,
                                                    ) {
                                                        Ok(v) => v,
                                                        Err(failure3) => {
                                                            failure = Into::into(failure3);
                                                            break 'catch;
                                                        }
                                                    }
                                                ))
                                            } else {
                                                panic!()
                                            };
                                        done.complete(temper_core::read_locked(&value));
                                        break 'ok;
                                    }
                                    *e.write().unwrap() = Some(failure.clone());
                                    *case_index.write().unwrap() = 1;
                                    continue 'outer;
                                }
                                *case_index.write().unwrap() = -1;
                            }
                            _ => {
                                return None;
                            }
                        }
                    },
                )
            })
        })
    });
    done.promise()
}

pub(crate) fn any(n: i32) -> Result<i32, AskError> {
    if n > 90 {
        return Err(Negative::new(n).into());
    }
    Ok(n)
}

struct CheckerStruct {
    port: Port,
    limit: RwLock<Option<i32>>,
}

#[derive(Clone)]
pub struct Checker(Arc<CheckerStruct>);

impl Checker {
    pub fn new(port: Port) -> Checker {
        Checker(Arc::new(CheckerStruct {
            port,
            limit: RwLock::new(Some(50)),
        }))
    }

    pub fn within(&self, n: i32) -> bool {
        if n >= 0 {
            ({
                let subject = self.limit();
                subject.unwrap_or(0)
            }) != n
        } else {
            false
        }
    }

    pub fn check(&self, n: i32) -> temper_core::Promise<i32> {
        let done: temper_core::PromiseBuilder<i32> = temper_core::PromiseBuilder::new();
        crate::support::run_async({
            let done = done.clone();
            let this = self.clone();
            Arc::new(move || {
                let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let value: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let m: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let got: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
                let e2: Arc<RwLock<Option<AskError>>> = Arc::new(RwLock::new(None));
                let e: Arc<RwLock<Option<temper_core::BrokenPromise>>> =
                    Arc::new(RwLock::new(None));
                let awaited: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                    Arc::new(RwLock::new(None));
                temper_core::SafeGenerator::from_fn({
                    let done = done.clone();
                    let value = value.clone();
                    let m = m.clone();
                    let got = got.clone();
                    let e = e.clone();
                    let e2 = e2.clone();
                    let case_index = case_index.clone();
                    let awaited = awaited.clone();
                    let this = this.clone();
                    Arc::new(move |generator: temper_core::SafeGenerator<()>| loop {
                        let case_index_local = temper_core::read_locked(&case_index);
                        *case_index.write().unwrap() = -1;
                        match case_index_local {
                            0 => {
                                if let Err(failure) = (|| {
                                    *m.write().unwrap() = any(n)?;
                                    if !this.within(temper_core::read_locked(&m)) {
                                        return Err(Negative::new(0).into());
                                    }
                                    Ok::<_, AskError>(())
                                })() {
                                    *e2.write().unwrap() = Some(failure.clone());
                                    *case_index.write().unwrap() = 1;
                                    continue;
                                }
                                *case_index.write().unwrap() = 4;
                            }
                            1 => {
                                done.break_with(temper_core::failure::failure(
                                    temper_core::read_locked(&e2).unwrap(),
                                ));
                                *case_index.write().unwrap() = -1;
                            }
                            2 => {
                                if let Err(failure) = Err::<(), Negative>(temper_core::with_cause(
                                    Negative::new(-1),
                                    temper_core::read_locked(&e).unwrap(),
                                )) {
                                    *e2.write().unwrap() = Some(AskError::new(failure.clone()));
                                    *case_index.write().unwrap() = 1;
                                    continue;
                                }
                            }
                            3 => {
                                *value.write().unwrap() = temper_core::read_locked(&got);
                                done.complete(temper_core::read_locked(&value));
                                *case_index.write().unwrap() = -1;
                            }
                            4 => {
                                *awaited.write().unwrap() =
                                    Some(this.0.port.ask(temper_core::read_locked(&m)));
                                *case_index.write().unwrap() = 5;
                                crate::support::awake_upon(
                                    temper_core::read_locked(&awaited).unwrap(),
                                    generator.clone(),
                                );
                                return Some(());
                            }
                            5 => {
                                if let Err(failure) = (|| {
                                    *got.write().unwrap() = temper_core::read_locked(&awaited)
                                        .as_ref()
                                        .unwrap()
                                        .get()?;
                                    Ok::<_, temper_core::BrokenPromise>(())
                                })() {
                                    *e.write().unwrap() = Some(failure.clone());
                                    *case_index.write().unwrap() = 2;
                                    continue;
                                }
                                *case_index.write().unwrap() = 3;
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

    pub fn limit(&self) -> Option<i32> {
        *self.0.limit.read().unwrap()
    }

    pub fn set_limit(&self, value: Option<i32>) {
        *self.0.limit.write().unwrap() = value;
    }
}

temper_core::impl_any_value_trait!(Checker, []);

pub(crate) fn noted(port: Port, n: i32) -> temper_core::Promise<Option<i32>> {
    let done: temper_core::PromiseBuilder<Option<i32>> = temper_core::PromiseBuilder::new();
    crate::support::run_async({
        let port = port.clone();
        let done = done.clone();
        Arc::new(move || {
            let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let value: Arc<RwLock<Option<i32>>> = Arc::new(RwLock::new(None));
            let got: Arc<RwLock<Option<i32>>> = Arc::new(RwLock::new(None));
            let e2: Arc<RwLock<Option<Negative>>> = Arc::new(RwLock::new(None));
            let e: Arc<RwLock<Option<temper_core::BrokenPromise>>> = Arc::new(RwLock::new(None));
            let awaited: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                Arc::new(RwLock::new(None));
            temper_core::SafeGenerator::from_fn({
                let port = port.clone();
                let done = done.clone();
                let value = value.clone();
                let got = got.clone();
                let e = e.clone();
                let e2 = e2.clone();
                let case_index = case_index.clone();
                let awaited = awaited.clone();
                Arc::new(move |generator: temper_core::SafeGenerator<()>| loop {
                    let case_index_local = temper_core::read_locked(&case_index);
                    *case_index.write().unwrap() = -1;
                    match case_index_local {
                        0 => {
                            *awaited.write().unwrap() = Some(port.ask(n));
                            *case_index.write().unwrap() = 4;
                            crate::support::awake_upon(
                                temper_core::read_locked(&awaited).unwrap(),
                                generator.clone(),
                            );
                            return Some(());
                        }
                        1 => {
                            done.break_with(temper_core::failure::failure(
                                temper_core::read_locked(&e2).unwrap(),
                            ));
                            *case_index.write().unwrap() = -1;
                        }
                        2 => {
                            if let Err(failure) = {
                                println!("noted");
                                Err::<(), Negative>(temper_core::with_cause(
                                    Negative::new(-2),
                                    temper_core::read_locked(&e).unwrap(),
                                ))
                            } {
                                *e2.write().unwrap() = Some(failure.clone());
                                *case_index.write().unwrap() = 1;
                                continue;
                            }
                        }
                        3 => {
                            *value.write().unwrap() = temper_core::read_locked(&got);
                            done.complete(temper_core::read_locked(&value));
                            *case_index.write().unwrap() = -1;
                        }
                        4 => {
                            if let Err(failure) = (|| {
                                *got.write().unwrap() = Some(
                                    temper_core::read_locked(&awaited).as_ref().unwrap().get()?,
                                );
                                Ok::<_, temper_core::BrokenPromise>(())
                            })() {
                                *e.write().unwrap() = Some(failure.clone());
                                *case_index.write().unwrap() = 2;
                                continue;
                            }
                            *case_index.write().unwrap() = 3;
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

pub(crate) fn first_over(limit: i32) -> i32 {
    let mut i: i32 = 1;
    loop {
        if i > limit {
            return i;
        }
        i = i.wrapping_mul(2);
    }
}

pub(crate) fn total(port: Port) -> temper_core::Promise<i32> {
    let done: temper_core::PromiseBuilder<i32> = temper_core::PromiseBuilder::new();
    crate::support::run_async({
        let port = port.clone();
        let done = done.clone();
        Arc::new(move || {
            let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let value: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let sum: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let i: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let one: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let e: Arc<RwLock<Option<temper_core::BrokenPromise>>> = Arc::new(RwLock::new(None));
            let awaited: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                Arc::new(RwLock::new(None));
            temper_core::SafeGenerator::from_fn({
                let port = port.clone();
                let done = done.clone();
                let value = value.clone();
                let sum = sum.clone();
                let i = i.clone();
                let one = one.clone();
                let e = e.clone();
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
                            done.break_with(temper_core::failure::failure(
                                temper_core::read_locked(&e).unwrap(),
                            ));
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
                            if temper_core::read_locked(&i) == 2 {
                                *case_index.write().unwrap() = 5;
                            } else {
                                *case_index.write().unwrap() = 6;
                            }
                        }
                        4 => {
                            *value.write().unwrap() = temper_core::read_locked(&sum);
                            done.complete(temper_core::read_locked(&value));
                            *case_index.write().unwrap() = -1;
                        }
                        5 => {
                            *i.write().unwrap() = temper_core::read_locked(&i).wrapping_add(1);
                            *case_index.write().unwrap() = 2;
                        }
                        6 => {
                            *awaited.write().unwrap() =
                                Some(port.ask(temper_core::read_locked(&i)));
                            *case_index.write().unwrap() = 7;
                            crate::support::awake_upon(
                                temper_core::read_locked(&awaited).unwrap(),
                                generator.clone(),
                            );
                            return Some(());
                        }
                        7 => {
                            if let Err(failure) = (|| {
                                *one.write().unwrap() =
                                    temper_core::read_locked(&awaited).as_ref().unwrap().get()?;
                                *sum.write().unwrap() = temper_core::read_locked(&sum)
                                    .wrapping_add(temper_core::read_locked(&one));
                                *i.write().unwrap() = temper_core::read_locked(&i).wrapping_add(1);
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

pub(crate) fn later<T: Clone + Send + Sync + 'static>(x: T) -> temper_core::Promise<T> {
    let done: temper_core::PromiseBuilder<T> = temper_core::PromiseBuilder::new();
    crate::support::run_async({
        let x = x.clone();
        let done = done.clone();
        Arc::new(move || {
            let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let value: Arc<RwLock<Option<T>>> = Arc::new(RwLock::new(None));
            temper_core::SafeGenerator::from_fn({
                let x = x.clone();
                let done = done.clone();
                let value = value.clone();
                let case_index = case_index.clone();
                Arc::new(move |_generator: temper_core::SafeGenerator<()>| {
                    let case_index_local = temper_core::read_locked(&case_index);
                    *case_index.write().unwrap() = -1;
                    if case_index_local == 0 {
                        *value.write().unwrap() = Some(x.clone());
                        done.complete(temper_core::read_locked(&value).unwrap());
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

pub(crate) fn deep(port: Port) -> temper_core::Promise<i32> {
    let done: temper_core::PromiseBuilder<i32> = temper_core::PromiseBuilder::new();
    crate::support::run_async({
        let port = port.clone();
        let done = done.clone();
        Arc::new(move || {
            let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let value: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let e: Arc<RwLock<Option<temper_core::BrokenPromise>>> = Arc::new(RwLock::new(None));
            let awaited: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                Arc::new(RwLock::new(None));
            temper_core::SafeGenerator::from_fn({
                let port = port.clone();
                let done = done.clone();
                let value = value.clone();
                let e = e.clone();
                let case_index = case_index.clone();
                let awaited = awaited.clone();
                Arc::new(move |generator: temper_core::SafeGenerator<()>| loop {
                    let case_index_local = temper_core::read_locked(&case_index);
                    *case_index.write().unwrap() = -1;
                    match case_index_local {
                        0 => {
                            *awaited.write().unwrap() = Some(ask_twice(port.clone(), -7));
                            *case_index.write().unwrap() = 2;
                            crate::support::awake_upon(
                                temper_core::read_locked(&awaited).unwrap(),
                                generator.clone(),
                            );
                            return Some(());
                        }
                        1 => {
                            done.break_with(temper_core::failure::failure(
                                temper_core::read_locked(&e).unwrap(),
                            ));
                            *case_index.write().unwrap() = -1;
                        }
                        2 => {
                            if let Err(failure) = (|| {
                                *value.write().unwrap() =
                                    temper_core::read_locked(&awaited).as_ref().unwrap().get()?;
                                done.complete(temper_core::read_locked(&value));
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
    done.promise()
}

pub(crate) fn halved(n: i32) -> temper_core::Promise<i32> {
    let done: temper_core::PromiseBuilder<i32> = temper_core::PromiseBuilder::new();
    crate::support::run_async({
        let done = done.clone();
        Arc::new(move || {
            let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let value: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            temper_core::SafeGenerator::from_fn({
                let done = done.clone();
                let value = value.clone();
                let case_index = case_index.clone();
                Arc::new(move |_generator: temper_core::SafeGenerator<()>| {
                    let case_index_local = temper_core::read_locked(&case_index);
                    *case_index.write().unwrap() = -1;
                    if case_index_local == 0 {
                        if let Err(e) = (|| {
                            *value.write().unwrap() = half(n)?;
                            done.complete(temper_core::read_locked(&value));
                            Ok::<_, Negative>(())
                        })() {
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

pub(crate) fn broken() -> temper_core::Promise<i32> {
    let done: temper_core::PromiseBuilder<i32> = temper_core::PromiseBuilder::new();
    done.break_promise();
    done.promise()
}

pub(crate) fn through() -> temper_core::Promise<i32> {
    let done: temper_core::PromiseBuilder<i32> = temper_core::PromiseBuilder::new();
    crate::support::run_async({
        let done = done.clone();
        Arc::new(move || {
            let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let value: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let e: Arc<RwLock<Option<temper_core::BrokenPromise>>> = Arc::new(RwLock::new(None));
            let awaited: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                Arc::new(RwLock::new(None));
            temper_core::SafeGenerator::from_fn({
                let done = done.clone();
                let value = value.clone();
                let e = e.clone();
                let case_index = case_index.clone();
                let awaited = awaited.clone();
                Arc::new(move |generator: temper_core::SafeGenerator<()>| loop {
                    let case_index_local = temper_core::read_locked(&case_index);
                    *case_index.write().unwrap() = -1;
                    match case_index_local {
                        0 => {
                            *awaited.write().unwrap() = Some(broken());
                            *case_index.write().unwrap() = 2;
                            crate::support::awake_upon(
                                temper_core::read_locked(&awaited).unwrap(),
                                generator.clone(),
                            );
                            return Some(());
                        }
                        1 => {
                            done.break_with(temper_core::failure::failure(
                                temper_core::read_locked(&e).unwrap(),
                            ));
                            *case_index.write().unwrap() = -1;
                        }
                        2 => {
                            if let Err(failure) = (|| {
                                *value.write().unwrap() =
                                    temper_core::read_locked(&awaited).as_ref().unwrap().get()?;
                                done.complete(temper_core::read_locked(&value));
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
    done.promise()
}

pub(crate) fn why(e: temper_core::BrokenPromise) -> Arc<String> {
    let cause = temper_core::Failure::cause(&e);
    if cause.is_some() && temper_core::is::<Negative>(cause.clone().unwrap()) {
        Arc::new(format!(
            "negative {}",
            temper_core::cast::<Negative>(cause.clone().unwrap())
                .unwrap()
                .0
                .n
        ))
    } else {
        let subject = cause.as_ref().map(|cause| cause.message());
        subject
            .clone()
            .unwrap_or_else(|| Arc::new("none".to_string()))
    }
}

pub(crate) fn explain(p: temper_core::Promise<i32>) -> temper_core::Promise<Arc<String>> {
    let done: temper_core::PromiseBuilder<Arc<String>> = temper_core::PromiseBuilder::new();
    crate::support::run_async({
        let p = p.clone();
        let done = done.clone();
        Arc::new(move || {
            let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let value: Arc<RwLock<Arc<String>>> = Arc::new(RwLock::new(Arc::new(String::new())));
            let e: Arc<RwLock<Option<temper_core::BrokenPromise>>> = Arc::new(RwLock::new(None));
            let t: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let awaited: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                Arc::new(RwLock::new(None));
            temper_core::SafeGenerator::from_fn({
                let p = p.clone();
                let done = done.clone();
                let value = value.clone();
                let e = e.clone();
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
                            *value.write().unwrap() = why(temper_core::read_locked(&e).unwrap());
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

pub(crate) fn search(port: Port, n: i32) -> temper_core::Promise<temper_core::List<i32>> {
    let done: temper_core::PromiseBuilder<temper_core::List<i32>> =
        temper_core::PromiseBuilder::new();
    crate::support::run_async({
        let port = port.clone();
        let done = done.clone();
        Arc::new(move || {
            let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let i: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let got: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let e: Arc<RwLock<Option<Arc<dyn temper_core::Failure>>>> = Arc::new(RwLock::new(None));
            let awaited: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                Arc::new(RwLock::new(None));
            temper_core::SafeGenerator::from_fn({
                let port = port.clone();
                let done = done.clone();
                let i = i.clone();
                let got = got.clone();
                let e = e.clone();
                let case_index = case_index.clone();
                let awaited = awaited.clone();
                Arc::new(move |generator: temper_core::SafeGenerator<()>| loop {
                    let case_index_local = temper_core::read_locked(&case_index);
                    *case_index.write().unwrap() = -1;
                    match case_index_local {
                        0 => {
                            *i.write().unwrap() = 1;
                            *case_index.write().unwrap() = 2;
                        }
                        1 => {
                            done.break_with(temper_core::read_locked(&e).unwrap());
                            *case_index.write().unwrap() = -1;
                        }
                        2 => {
                            if temper_core::read_locked(&i) < 3 {
                                *case_index.write().unwrap() = 3;
                            } else {
                                *case_index.write().unwrap() = 4;
                            }
                        }
                        3 => {
                            *awaited.write().unwrap() =
                                Some(port.ask(temper_core::read_locked(&i)));
                            *case_index.write().unwrap() = 5;
                            crate::support::awake_upon(
                                temper_core::read_locked(&awaited).unwrap(),
                                generator.clone(),
                            );
                            return Some(());
                        }
                        4 => {
                            if let Err(failure) =
                                Err::<(), Negative>(Negative::new(n.wrapping_neg()))
                            {
                                *e.write().unwrap() =
                                    Some(temper_core::failure::failure(failure.clone()));
                                *case_index.write().unwrap() = 1;
                                continue;
                            }
                        }
                        5 => {
                            if let Err(failure) = (|| {
                                *got.write().unwrap() =
                                    temper_core::read_locked(&awaited).as_ref().unwrap().get()?;
                                if temper_core::read_locked(&got) == n {
                                    *case_index.write().unwrap() = 6;
                                } else {
                                    *case_index.write().unwrap() = 7;
                                }
                                Ok::<_, temper_core::BrokenPromise>(())
                            })() {
                                *e.write().unwrap() =
                                    Some(temper_core::failure::failure(failure.clone()));
                                *case_index.write().unwrap() = 1;
                                continue;
                            }
                        }
                        6 => {
                            done.complete(Arc::new(vec![temper_core::read_locked(&i)]));
                            return None;
                        }
                        7 => {
                            *i.write().unwrap() = temper_core::read_locked(&i).wrapping_add(1);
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

pub(crate) fn sure(n: i32) -> Result<temper_core::List<i32>, Negative> {
    if n > 0 {
        return Ok(Arc::new(vec![n]));
    }
    Err(Negative::new(n))
}

pub(crate) fn found(port: Port, n: i32) -> temper_core::Promise<i32> {
    let done: temper_core::PromiseBuilder<i32> = temper_core::PromiseBuilder::new();
    crate::support::run_async({
        let port = port.clone();
        let done = done.clone();
        Arc::new(move || {
            let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let value: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let cause: Arc<RwLock<Option<Arc<dyn temper_core::Failure>>>> =
                Arc::new(RwLock::new(None));
            let e: Arc<RwLock<Option<temper_core::BrokenPromise>>> = Arc::new(RwLock::new(None));
            let t: Arc<RwLock<Option<temper_core::List<i32>>>> = Arc::new(RwLock::new(None));
            let awaited: Arc<RwLock<Option<temper_core::Promise<temper_core::List<i32>>>>> =
                Arc::new(RwLock::new(None));
            temper_core::SafeGenerator::from_fn({
                let port = port.clone();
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
                            *awaited.write().unwrap() = Some(search(port.clone(), n));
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
                                    && temper_core::is::<Negative>(
                                        temper_core::read_locked(&cause).unwrap(),
                                    )
                                {
                                    temper_core::cast::<Negative>(
                                        temper_core::read_locked(&cause).unwrap(),
                                    )
                                    .unwrap()
                                    .0
                                    .n
                                } else {
                                    0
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
                                *t.write().unwrap() = Some(
                                    temper_core::read_locked(&awaited).as_ref().unwrap().get()?,
                                );
                                *value.write().unwrap() = temper_core::ListedTrait::len(
                                    temper_core::read_locked(&t).as_ref().unwrap(),
                                );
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

pub(crate) fn tried(port: Port, n: i32) -> temper_core::Promise<Arc<String>> {
    let done: temper_core::PromiseBuilder<Arc<String>> = temper_core::PromiseBuilder::new();
    crate::support::run_async({
        let port = port.clone();
        let done = done.clone();
        Arc::new(move || {
            let case_index: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let value: Arc<RwLock<Arc<String>>> = Arc::new(RwLock::new(Arc::new(String::new())));
            let got: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let caught: Arc<RwLock<Option<temper_core::BrokenPromise>>> =
                Arc::new(RwLock::new(None));
            let held: Arc<RwLock<Option<i32>>> = Arc::new(RwLock::new(None));
            let e: Arc<RwLock<Option<temper_core::BrokenPromise>>> = Arc::new(RwLock::new(None));
            let part: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let caught2: Arc<RwLock<Option<Negative>>> = Arc::new(RwLock::new(None));
            let held2: Arc<RwLock<Option<i32>>> = Arc::new(RwLock::new(None));
            let e2: Arc<RwLock<Option<Negative>>> = Arc::new(RwLock::new(None));
            let more: Arc<RwLock<i32>> = Arc::new(RwLock::new(0));
            let e4: Arc<RwLock<Option<Negative>>> = Arc::new(RwLock::new(None));
            let failure: Arc<RwLock<Option<temper_core::BrokenPromise>>> =
                Arc::new(RwLock::new(None));
            let awaited: Arc<RwLock<Option<temper_core::Promise<i32>>>> =
                Arc::new(RwLock::new(None));
            temper_core::SafeGenerator::from_fn({
                let port = port.clone();
                let done = done.clone();
                let value = value.clone();
                let got = got.clone();
                let caught = caught.clone();
                let failure = failure.clone();
                let held = held.clone();
                let e = e.clone();
                let part = part.clone();
                let caught2 = caught2.clone();
                let held2 = held2.clone();
                let e2 = e2.clone();
                let more = more.clone();
                let e4 = e4.clone();
                let case_index = case_index.clone();
                let awaited = awaited.clone();
                Arc::new(move |generator: temper_core::SafeGenerator<()>| loop {
                    let case_index_local = temper_core::read_locked(&case_index);
                    *case_index.write().unwrap() = -1;
                    match case_index_local {
                        0 => {
                            *caught.write().unwrap() = None;
                            *held.write().unwrap() = None;
                            *case_index.write().unwrap() = 4;
                        }
                        1 => {
                            done.break_with(temper_core::failure::failure(
                                temper_core::read_locked(&e4).unwrap(),
                            ));
                            *case_index.write().unwrap() = -1;
                        }
                        2 => {
                            *caught.write().unwrap() =
                                Some(temper_core::read_locked(&failure).unwrap());
                            *case_index.write().unwrap() = 3;
                        }
                        3 => {
                            if temper_core::read_locked(&held).is_none() {
                                *case_index.write().unwrap() = 6;
                            } else {
                                *case_index.write().unwrap() = 8;
                            }
                        }
                        4 => {
                            *awaited.write().unwrap() = Some(port.ask(n));
                            *case_index.write().unwrap() = 5;
                            crate::support::awake_upon(
                                temper_core::read_locked(&awaited).unwrap(),
                                generator.clone(),
                            );
                            return Some(());
                        }
                        5 => {
                            if let Err(failure2) = (|| {
                                *held.write().unwrap() = Some(
                                    temper_core::read_locked(&awaited).as_ref().unwrap().get()?,
                                );
                                Ok::<_, temper_core::BrokenPromise>(())
                            })() {
                                *failure.write().unwrap() = Some(failure2.clone());
                                *case_index.write().unwrap() = 2;
                                continue;
                            }
                            *case_index.write().unwrap() = 3;
                        }
                        6 => {
                            *e.write().unwrap() = Some(temper_core::read_locked(&caught).unwrap());
                            done.complete(Arc::new(format!(
                                "no: {}",
                                why(temper_core::read_locked(&e).unwrap())
                            )));
                            return None;
                        }
                        7 => {
                            *caught2.write().unwrap() = None;
                            *held2.write().unwrap() = None;
                            if let Err(failure2) = (|| {
                                *held2.write().unwrap() =
                                    Some(half(temper_core::read_locked(&got).wrapping_sub(8))?);
                                Ok::<_, Negative>(())
                            })() {
                                *caught2.write().unwrap() = Some(failure2.clone());
                            }
                            if temper_core::read_locked(&held2).is_none() {
                                *case_index.write().unwrap() = 9;
                            } else {
                                *case_index.write().unwrap() = 11;
                            }
                        }
                        8 => {
                            *got.write().unwrap() = temper_core::read_locked(&held).unwrap();
                            *case_index.write().unwrap() = 7;
                        }
                        9 => {
                            *e2.write().unwrap() =
                                Some(temper_core::read_locked(&caught2).unwrap());
                            done.complete(Arc::new(format!(
                                "low {}",
                                temper_core::read_locked(&e2).as_ref().unwrap().0.n
                            )));
                            return None;
                        }
                        10 => {
                            if let Err(failure2) = (|| {
                                *more.write().unwrap() = half(temper_core::read_locked(&part))
                                    .map_err(|e3| {
                                        println!("less {}", e3.0.n);
                                        e3.clone()
                                    })?;
                                if temper_core::read_locked(&more) > 9 {
                                    *case_index.write().unwrap() = 12;
                                } else {
                                    *case_index.write().unwrap() = 13;
                                }
                                Ok::<_, Negative>(())
                            })() {
                                *e4.write().unwrap() = Some(failure2.clone());
                                *case_index.write().unwrap() = 1;
                                continue;
                            }
                        }
                        11 => {
                            *part.write().unwrap() = temper_core::read_locked(&held2).unwrap();
                            *case_index.write().unwrap() = 10;
                        }
                        12 => {
                            done.complete(Arc::new("more".to_string()));
                            return None;
                        }
                        13 => {
                            *value.write().unwrap() =
                                Arc::new(format!("gave {}", temper_core::read_locked(&part)));
                            done.complete(temper_core::read_locked(&value));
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
    done.promise()
}

static DOUBLER: OnceLock<Doubler> = OnceLock::new();

pub(crate) fn doubler() -> Doubler {
    crate::support::initialized(|| DOUBLER.get()).clone()
}
