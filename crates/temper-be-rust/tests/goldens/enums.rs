use std::sync::{Arc, OnceLock};
use temper_core::ToArcString;

pub(crate) fn init() -> temper_core::Result<()> {
    static INIT_ONCE: OnceLock<temper_core::Result<()>> = OnceLock::new();
    INIT_ONCE
        .get_or_init(|| {
            LEVEL__LOW
                .set(Level::new(0, "Low"))
                .unwrap_or_else(|_| panic!());
            LEVEL__MIDDLE
                .set(Level::new(1, "Middle"))
                .unwrap_or_else(|_| panic!());
            LEVEL__HIGH
                .set(Level::new(2, "High"))
                .unwrap_or_else(|_| panic!());
            WORD__NONE
                .set(Word::new(0, "None"))
                .unwrap_or_else(|_| panic!());
            WORD__DEFAULT
                .set(Word::new(1, "Default"))
                .unwrap_or_else(|_| panic!());
            WORD__TRUE
                .set(Word::new(2, "True"))
                .unwrap_or_else(|_| panic!());
            WORD__SELF_
                .set(Word::new(3, "Self"))
                .unwrap_or_else(|_| panic!());
            SIDE__LEFT
                .set(Side::new(0, "Left"))
                .unwrap_or_else(|_| panic!());
            SIDE__RIGHT
                .set(Side::new(1, "Right"))
                .unwrap_or_else(|_| panic!());
            GEAR__PARK
                .set(Gear::new(0, "Park"))
                .unwrap_or_else(|_| panic!());
            GEAR__DRIVE
                .set(Gear::new(1, "Drive"))
                .unwrap_or_else(|_| panic!());
            let levels: temper_core::List<Level> = Arc::new(vec![Level::high(), Level::low()]);
            println!(
                "{}",
                temper_core::listed::join(
                    &levels,
                    Arc::new(" ".to_string()),
                    &(|l: Level| Arc::new(format!("{}={}", l.0.name, l.0.ordinal))),
                )
            );
            println!(
                "{} {} {}",
                temper_core::ListedTrait::get(&levels, 1) == Level::low(),
                temper_core::ListedTrait::get(&levels, 0) == Level::low(),
                temper_core::ListedTrait::get(&levels, 0) != Level::low()
            );
            println!(
                "{}, {}, {}",
                say(Described::new(Level::low())),
                say(Described::new(Level::low().next())),
                say(Described::new(Level::middle().next()))
            );
            println!(
                "{} {} {} {}",
                act(crate::link::LinkStep::send_test()),
                act(crate::link::LinkStep::close()),
                crate::link::LinkStep::close().ends(),
                crate::link::LinkStep::wait().ends()
            );
            let found = crate::link::LinkStep::from_code(1);
            let missing = crate::link::LinkStep::from_code(9);
            println!(
                "{} {}",
                if let Some(found) = &found {
                    found.name()
                } else {
                    Arc::new("?".to_string())
                },
                missing.is_none()
            );
            println!(
                "{} {} {} {}",
                Word::none().0.name,
                Word::default().0.ordinal,
                Word::r#true() == Word::self_(),
                local()
            );
            println!("{}", Gear::park() == Gear::drive());
            Ok(())
        })
        .clone()
}

pub trait DescribedTrait:
    temper_core::AsAnyValue + temper_core::AnyValueTrait + Send + Sync
{
    fn clone_boxed(&self) -> Described;

    fn describe(&self) -> Arc<String>;
}

#[derive(Clone)]
pub struct Described(Arc<dyn DescribedTrait>);

impl Described {
    pub fn new(selfish: impl DescribedTrait + 'static) -> Described {
        Described(Arc::new(selfish))
    }
}

impl DescribedTrait for Described {
    fn clone_boxed(&self) -> Described {
        DescribedTrait::clone_boxed(&*self.0)
    }

    fn describe(&self) -> Arc<String> {
        DescribedTrait::describe(&*self.0)
    }
}

temper_core::impl_any_value_trait_for_interface!(Described);

impl std::ops::Deref for Described {
    type Target = dyn DescribedTrait;

    fn deref(&self) -> &Self::Target {
        &*self.0
    }
}

struct LevelStruct {
    ordinal: i32,
    name: Arc<String>,
}

#[derive(Clone)]
pub struct Level(Arc<LevelStruct>);

static LEVEL__LOW: OnceLock<Level> = OnceLock::new();

static LEVEL__MIDDLE: OnceLock<Level> = OnceLock::new();

static LEVEL__HIGH: OnceLock<Level> = OnceLock::new();

impl Level {
    pub fn low() -> Level {
        crate::support::initialized(|| LEVEL__LOW.get()).clone()
    }

    pub fn middle() -> Level {
        crate::support::initialized(|| LEVEL__MIDDLE.get()).clone()
    }

    pub fn high() -> Level {
        crate::support::initialized(|| LEVEL__HIGH.get()).clone()
    }

    fn new(ordinal: i32, name: impl ToArcString) -> Level {
        let name = name.to_arc_string();
        Level(Arc::new(LevelStruct { ordinal, name }))
    }

    #[allow(clippy::should_implement_trait)]
    pub fn eq(&self, other: Level) -> bool {
        self.0.ordinal == other.0.ordinal
    }

    pub fn next(&self) -> Level {
        let subject = self.clone();
        if subject == Level::low() {
            Level::middle()
        } else {
            Level::high()
        }
    }

    pub fn describe(&self) -> Arc<String> {
        Arc::new(format!("level {}", self.0.name))
    }

    pub fn ordinal(&self) -> i32 {
        self.0.ordinal
    }

    pub fn name(&self) -> Arc<String> {
        self.0.name.clone()
    }
}

impl PartialEq for Level {
    fn eq(&self, other: &Level) -> bool {
        Level::eq(self, other.clone())
    }
}

impl DescribedTrait for Level {
    fn clone_boxed(&self) -> Described {
        Described::new(self.clone())
    }

    fn describe(&self) -> Arc<String> {
        self.describe()
    }
}

temper_core::impl_any_value_trait!(Level, [Described]);

struct WordStruct {
    ordinal: i32,
    name: Arc<String>,
}

#[derive(Clone)]
pub(crate) struct Word(Arc<WordStruct>);

static WORD__NONE: OnceLock<Word> = OnceLock::new();

static WORD__DEFAULT: OnceLock<Word> = OnceLock::new();

static WORD__TRUE: OnceLock<Word> = OnceLock::new();

static WORD__SELF_: OnceLock<Word> = OnceLock::new();

impl Word {
    pub fn none() -> Word {
        crate::support::initialized(|| WORD__NONE.get()).clone()
    }

    pub fn default() -> Word {
        crate::support::initialized(|| WORD__DEFAULT.get()).clone()
    }

    pub fn r#true() -> Word {
        crate::support::initialized(|| WORD__TRUE.get()).clone()
    }

    pub fn self_() -> Word {
        crate::support::initialized(|| WORD__SELF_.get()).clone()
    }

    fn new(ordinal: i32, name: impl ToArcString) -> Word {
        let name = name.to_arc_string();
        Word(Arc::new(WordStruct { ordinal, name }))
    }

    pub fn eq(&self, other: Word) -> bool {
        self.0.ordinal == other.0.ordinal
    }
}

impl PartialEq for Word {
    fn eq(&self, other: &Word) -> bool {
        Word::eq(self, other.clone())
    }
}

temper_core::impl_any_value_trait!(Word, []);

pub(crate) fn say(d: Described) -> Arc<String> {
    d.describe()
}

pub(crate) fn act(a: crate::link::LinkStep) -> Arc<String> {
    if a == crate::link::LinkStep::wait() || a == crate::link::LinkStep::send_test() {
        Arc::new(format!("keep {}", a.name()))
    } else if a == crate::link::LinkStep::close() {
        Arc::new("close".to_string())
    } else {
        panic!();
    }
}

struct SideStruct {
    ordinal: i32,
    name: Arc<String>,
}

#[derive(Clone)]
pub(crate) struct Side(Arc<SideStruct>);

static SIDE__LEFT: OnceLock<Side> = OnceLock::new();

static SIDE__RIGHT: OnceLock<Side> = OnceLock::new();

impl Side {
    pub fn left() -> Side {
        crate::support::initialized(|| SIDE__LEFT.get()).clone()
    }

    pub fn right() -> Side {
        crate::support::initialized(|| SIDE__RIGHT.get()).clone()
    }

    fn new(ordinal: i32, name: impl ToArcString) -> Side {
        let name = name.to_arc_string();
        Side(Arc::new(SideStruct { ordinal, name }))
    }

    #[allow(dead_code)]
    pub fn eq(&self, other: Side) -> bool {
        self.0.ordinal == other.0.ordinal
    }
}

impl PartialEq for Side {
    fn eq(&self, other: &Side) -> bool {
        Side::eq(self, other.clone())
    }
}

temper_core::impl_any_value_trait!(Side, []);

pub(crate) fn local() -> Arc<String> {
    Arc::new(format!(
        "{} {}",
        Side::left().0.name,
        Side::right().0.ordinal
    ))
}

struct GearStruct {
    ordinal: i32,
    #[allow(dead_code)]
    name: Arc<String>,
}

#[derive(Clone)]
pub(crate) struct Gear(Arc<GearStruct>);

static GEAR__PARK: OnceLock<Gear> = OnceLock::new();

static GEAR__DRIVE: OnceLock<Gear> = OnceLock::new();

impl Gear {
    pub fn park() -> Gear {
        crate::support::initialized(|| GEAR__PARK.get()).clone()
    }

    pub fn drive() -> Gear {
        crate::support::initialized(|| GEAR__DRIVE.get()).clone()
    }

    fn new(ordinal: i32, name: impl ToArcString) -> Gear {
        let name = name.to_arc_string();
        Gear(Arc::new(GearStruct { ordinal, name }))
    }

    pub fn eq(&self, other: Gear) -> bool {
        self.0.ordinal == other.0.ordinal
    }
}

impl PartialEq for Gear {
    fn eq(&self, other: &Gear) -> bool {
        Gear::eq(self, other.clone())
    }
}

temper_core::impl_any_value_trait!(Gear, []);
