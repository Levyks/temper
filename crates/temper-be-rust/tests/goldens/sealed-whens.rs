use std::sync::{Arc, OnceLock};
use temper_core::ToArcString;

pub(crate) fn init() -> temper_core::Result<()> {
    static INIT_ONCE: OnceLock<temper_core::Result<()>> = OnceLock::new();
    INIT_ONCE
        .get_or_init(|| {
            let dot = shape_of(1);
            let line = shape_of(2);
            println!(
                "{} {} {} {}",
                named(dot.clone()),
                named(line.clone()),
                pair(dot.clone(), line.clone()),
                pair(line.clone(), dot.clone())
            );
            println!(
                "{} {} {} {}",
                code(line.clone(), true),
                code(dot.clone(), false),
                code(line.clone(), false),
                Namer::new().name(line.clone())
            );
            println!(
                "{} {} {} {}",
                kind(None),
                kind(Some(Body::new(Wire::new()))),
                kind(Some(Body::new(Cube::new()))),
                kind(Some(Body::new(Ball::new())))
            );
            println!(
                "{}, {}",
                told(Outcome::new(Done::new(7))),
                told(Outcome::new(Failed::new("failed")))
            );
            Ok(())
        })
        .clone()
}

pub(crate) trait ShapeTrait:
    temper_core::AsAnyValue + temper_core::AnyValueTrait + Send + Sync
{
    #[allow(dead_code)]
    fn clone_boxed(&self) -> Shape;

    fn size(&self) -> i32;
}

#[derive(Clone)]
pub(crate) struct Shape(Arc<dyn ShapeTrait>);

impl Shape {
    pub fn new(selfish: impl ShapeTrait + 'static) -> Shape {
        Shape(Arc::new(selfish))
    }
}

impl ShapeTrait for Shape {
    fn clone_boxed(&self) -> Shape {
        ShapeTrait::clone_boxed(&*self.0)
    }

    fn size(&self) -> i32 {
        ShapeTrait::size(&*self.0)
    }
}

temper_core::impl_any_value_trait_for_interface!(Shape);

impl std::ops::Deref for Shape {
    type Target = dyn ShapeTrait;

    fn deref(&self) -> &Self::Target {
        &*self.0
    }
}

struct DotStruct {
    size: i32,
}

#[derive(Clone)]
pub(crate) struct Dot(Arc<DotStruct>);

impl Dot {
    pub fn new(size: i32) -> Dot {
        Dot(Arc::new(DotStruct { size }))
    }

    pub fn size(&self) -> i32 {
        self.0.size
    }
}

impl ShapeTrait for Dot {
    fn clone_boxed(&self) -> Shape {
        Shape::new(self.clone())
    }

    fn size(&self) -> i32 {
        self.size()
    }
}

temper_core::impl_any_value_trait!(Dot, [Shape]);

struct LineStruct {
    size: i32,
}

#[derive(Clone)]
pub(crate) struct Line(Arc<LineStruct>);

impl Line {
    pub fn new(size: i32) -> Line {
        Line(Arc::new(LineStruct { size }))
    }

    pub fn size(&self) -> i32 {
        self.0.size
    }
}

impl ShapeTrait for Line {
    fn clone_boxed(&self) -> Shape {
        Shape::new(self.clone())
    }

    fn size(&self) -> i32 {
        self.size()
    }
}

temper_core::impl_any_value_trait!(Line, [Shape]);

pub(crate) fn shape_of(n: i32) -> Shape {
    if n > 1 {
        Shape::new(Line::new(n))
    } else {
        Shape::new(Dot::new(n))
    }
}

pub(crate) fn named(s: Shape) -> Arc<String> {
    let name = if temper_core::is::<Dot>(s.clone()) {
        Arc::new("dot".to_string())
    } else if temper_core::is::<Line>(s.clone()) {
        Arc::new("line".to_string())
    } else {
        panic!()
    };
    name.clone()
}

pub(crate) fn pair(s: Shape, t: Shape) -> Arc<String> {
    if temper_core::is::<Dot>(s.clone()) {
        if temper_core::is::<Dot>(t.clone()) {
            Arc::new("dd".to_string())
        } else if temper_core::is::<Line>(t.clone()) {
            Arc::new("dl".to_string())
        } else {
            panic!();
        }
    } else if temper_core::is::<Line>(s.clone()) {
        Arc::new("l".to_string())
    } else {
        panic!();
    }
}

pub(crate) fn doubled(n: i32) -> i32 {
    n.wrapping_mul(2)
}

pub(crate) fn code(s: Shape, early: bool) -> i32 {
    if early {
        return if temper_core::is::<Dot>(s.clone()) {
            1
        } else if temper_core::is::<Line>(s.clone()) {
            2
        } else {
            panic!()
        };
    }
    if s.size() > 1 {
        if temper_core::is::<Dot>(s.clone()) {
            10
        } else if temper_core::is::<Line>(s.clone()) {
            20
        } else {
            panic!();
        }
    } else {
        doubled(if temper_core::is::<Dot>(s.clone()) {
            3
        } else if temper_core::is::<Line>(s.clone()) {
            4
        } else {
            panic!()
        })
    }
}

struct NamerStruct {}

#[derive(Clone)]
pub(crate) struct Namer(Arc<NamerStruct>);

impl Namer {
    pub fn new() -> Namer {
        Namer(Arc::new(NamerStruct {}))
    }

    pub fn name(&self, s: Shape) -> Arc<String> {
        if temper_core::is::<Dot>(s.clone()) {
            Arc::new("a dot".to_string())
        } else if temper_core::is::<Line>(s.clone()) {
            Arc::new("a line".to_string())
        } else {
            panic!();
        }
    }
}

temper_core::impl_any_value_trait!(Namer, []);

pub(crate) trait BodyTrait:
    temper_core::AsAnyValue + temper_core::AnyValueTrait + Send + Sync
{
    #[allow(dead_code)]
    fn clone_boxed(&self) -> Body;
}

#[derive(Clone)]
pub(crate) struct Body(Arc<dyn BodyTrait>);

impl Body {
    pub fn new(selfish: impl BodyTrait + 'static) -> Body {
        Body(Arc::new(selfish))
    }
}

impl BodyTrait for Body {
    fn clone_boxed(&self) -> Body {
        BodyTrait::clone_boxed(&*self.0)
    }
}

temper_core::impl_any_value_trait_for_interface!(Body);

impl std::ops::Deref for Body {
    type Target = dyn BodyTrait;

    fn deref(&self) -> &Self::Target {
        &*self.0
    }
}

struct SheetStruct {}

#[derive(Clone)]
pub(crate) struct Sheet(Arc<SheetStruct>);

impl Sheet {
    #[allow(dead_code)]
    pub fn new() -> Sheet {
        Sheet(Arc::new(SheetStruct {}))
    }
}

impl BodyTrait for Sheet {
    fn clone_boxed(&self) -> Body {
        Body::new(self.clone())
    }
}

temper_core::impl_any_value_trait!(Sheet, [Body]);

struct WireStruct {}

#[derive(Clone)]
pub(crate) struct Wire(Arc<WireStruct>);

impl Wire {
    pub fn new() -> Wire {
        Wire(Arc::new(WireStruct {}))
    }
}

impl BodyTrait for Wire {
    fn clone_boxed(&self) -> Body {
        Body::new(self.clone())
    }
}

temper_core::impl_any_value_trait!(Wire, [Body]);

pub(crate) trait SolidTrait:
    temper_core::AsAnyValue + temper_core::AnyValueTrait + Send + Sync + BodyTrait
{
    #[allow(dead_code)]
    fn clone_boxed(&self) -> Solid;
}

#[derive(Clone)]
pub(crate) struct Solid(Arc<dyn SolidTrait>);

impl Solid {
    pub fn new(selfish: impl SolidTrait + 'static) -> Solid {
        Solid(Arc::new(selfish))
    }
}

impl SolidTrait for Solid {
    fn clone_boxed(&self) -> Solid {
        SolidTrait::clone_boxed(&*self.0)
    }
}

impl BodyTrait for Solid {
    fn clone_boxed(&self) -> Body {
        BodyTrait::clone_boxed(&*self.0)
    }
}

temper_core::impl_any_value_trait_for_interface!(Solid);

impl std::ops::Deref for Solid {
    type Target = dyn SolidTrait;

    fn deref(&self) -> &Self::Target {
        &*self.0
    }
}

struct CubeStruct {}

#[derive(Clone)]
pub(crate) struct Cube(Arc<CubeStruct>);

impl Cube {
    pub fn new() -> Cube {
        Cube(Arc::new(CubeStruct {}))
    }
}

impl SolidTrait for Cube {
    fn clone_boxed(&self) -> Solid {
        Solid::new(self.clone())
    }
}

impl BodyTrait for Cube {
    fn clone_boxed(&self) -> Body {
        Body::new(self.clone())
    }
}

temper_core::impl_any_value_trait!(Cube, [Solid, Body]);

struct BallStruct {}

#[derive(Clone)]
pub(crate) struct Ball(Arc<BallStruct>);

impl Ball {
    pub fn new() -> Ball {
        Ball(Arc::new(BallStruct {}))
    }
}

impl SolidTrait for Ball {
    fn clone_boxed(&self) -> Solid {
        Solid::new(self.clone())
    }
}

impl BodyTrait for Ball {
    fn clone_boxed(&self) -> Body {
        Body::new(self.clone())
    }
}

temper_core::impl_any_value_trait!(Ball, [Solid, Body]);

pub(crate) fn kind(b: Option<Body>) -> Arc<String> {
    if let Some(b) = &b {
        if temper_core::is::<Sheet>(b.clone()) || temper_core::is::<Wire>(b.clone()) {
            Arc::new("thin".to_string())
        } else if temper_core::is::<Cube>(b.clone()) {
            Arc::new("cube".to_string())
        } else if temper_core::is::<Ball>(b.clone()) {
            Arc::new("ball".to_string())
        } else {
            panic!();
        }
    } else {
        Arc::new("none".to_string())
    }
}

pub(crate) trait OutcomeTrait<T: Clone + Send + Sync + 'static>:
    temper_core::AsAnyValue + temper_core::AnyValueTrait + Send + Sync
{
    #[allow(dead_code)]
    fn clone_boxed(&self) -> Outcome<T>;
}

#[derive(Clone)]
pub(crate) struct Outcome<T: Clone + Send + Sync + 'static>(Arc<dyn OutcomeTrait<T>>);

impl<T: Clone + Send + Sync + 'static> Outcome<T> {
    pub fn new(selfish: impl OutcomeTrait<T> + 'static) -> Outcome<T> {
        Outcome(Arc::new(selfish))
    }
}

impl<T: Clone + Send + Sync + 'static> OutcomeTrait<T> for Outcome<T> {
    fn clone_boxed(&self) -> Outcome<T> {
        OutcomeTrait::clone_boxed(&*self.0)
    }
}

temper_core::impl_any_value_trait_for_interface!(Outcome<T>);

impl<T: Clone + Send + Sync + 'static> std::ops::Deref for Outcome<T> {
    type Target = dyn OutcomeTrait<T>;

    fn deref(&self) -> &Self::Target {
        &*self.0
    }
}

struct DoneStruct<T: Clone + Send + Sync + 'static> {
    value: T,
}

#[derive(Clone)]
pub(crate) struct Done<T: Clone + Send + Sync + 'static>(Arc<DoneStruct<T>>);

impl<T: Clone + Send + Sync + 'static> Done<T> {
    pub fn new(value: T) -> Done<T> {
        Done(Arc::new(DoneStruct { value }))
    }
}

impl<T: Clone + Send + Sync + 'static> OutcomeTrait<T> for Done<T> {
    fn clone_boxed(&self) -> Outcome<T> {
        Outcome::new(self.clone())
    }
}

temper_core::impl_any_value_trait!(Done<T>, [Outcome<T>]);

struct FailedStruct<T: Clone + Send + Sync + 'static> {
    why: Arc<String>,
    phantom_t: std::marker::PhantomData<T>,
}

#[derive(Clone)]
pub(crate) struct Failed<T: Clone + Send + Sync + 'static>(Arc<FailedStruct<T>>);

impl<T: Clone + Send + Sync + 'static> Failed<T> {
    pub fn new(why: impl ToArcString) -> Failed<T> {
        let why = why.to_arc_string();
        Failed(Arc::new(FailedStruct {
            why,
            phantom_t: std::marker::PhantomData,
        }))
    }
}

impl<T: Clone + Send + Sync + 'static> OutcomeTrait<T> for Failed<T> {
    fn clone_boxed(&self) -> Outcome<T> {
        Outcome::new(self.clone())
    }
}

temper_core::impl_any_value_trait!(Failed<T>, [Outcome<T>]);

pub(crate) fn told(o: Outcome<i32>) -> Arc<String> {
    if temper_core::is::<Done<i32>>(o.clone()) {
        Arc::new(format!(
            "done {}",
            temper_core::cast::<Done<i32>>(o.clone()).unwrap().0.value
        ))
    } else if temper_core::is::<Failed<i32>>(o.clone()) {
        temper_core::cast::<Failed<i32>>(o.clone())
            .unwrap()
            .0
            .why
            .clone()
    } else {
        panic!();
    }
}
