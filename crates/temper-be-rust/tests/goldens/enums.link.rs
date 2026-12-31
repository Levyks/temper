use std::sync::{Arc, OnceLock};
use temper_core::ToArcString;

pub(crate) fn init() -> temper_core::Result<()> {
    static INIT_ONCE: OnceLock<temper_core::Result<()>> = OnceLock::new();
    INIT_ONCE
        .get_or_init(|| {
            LINK_STEP__WAIT
                .set(LinkStep::new(0, "Wait"))
                .unwrap_or_else(|_| panic!());
            LINK_STEP__SEND_TEST
                .set(LinkStep::new(1, "SendTest"))
                .unwrap_or_else(|_| panic!());
            LINK_STEP__CLOSE
                .set(LinkStep::new(2, "Close"))
                .unwrap_or_else(|_| panic!());
            Ok(())
        })
        .clone()
}

struct LinkStepStruct {
    ordinal: i32,
    name: Arc<String>,
}

#[derive(Clone)]
pub struct LinkStep(Arc<LinkStepStruct>);

static LINK_STEP__WAIT: OnceLock<LinkStep> = OnceLock::new();

static LINK_STEP__SEND_TEST: OnceLock<LinkStep> = OnceLock::new();

static LINK_STEP__CLOSE: OnceLock<LinkStep> = OnceLock::new();

impl LinkStep {
    pub fn wait() -> LinkStep {
        crate::support::initialized(|| LINK_STEP__WAIT.get()).clone()
    }

    pub fn send_test() -> LinkStep {
        crate::support::initialized(|| LINK_STEP__SEND_TEST.get()).clone()
    }

    pub fn close() -> LinkStep {
        crate::support::initialized(|| LINK_STEP__CLOSE.get()).clone()
    }

    fn new(ordinal: i32, name: impl ToArcString) -> LinkStep {
        let name = name.to_arc_string();
        LinkStep(Arc::new(LinkStepStruct { ordinal, name }))
    }

    #[allow(clippy::should_implement_trait)]
    pub fn eq(&self, other: LinkStep) -> bool {
        self.0.ordinal == other.0.ordinal
    }

    pub fn ends(&self) -> bool {
        self.eq(LinkStep::close())
    }

    pub fn from_code(code: i32) -> Option<LinkStep> {
        if code == 0 {
            Some(LinkStep::wait())
        } else if code == 1 {
            Some(LinkStep::send_test())
        } else if code == 2 {
            Some(LinkStep::close())
        } else {
            None
        }
    }

    pub fn ordinal(&self) -> i32 {
        self.0.ordinal
    }

    pub fn name(&self) -> Arc<String> {
        self.0.name.clone()
    }
}

impl PartialEq for LinkStep {
    fn eq(&self, other: &LinkStep) -> bool {
        LinkStep::eq(self, other.clone())
    }
}

temper_core::impl_any_value_trait!(LinkStep, []);
