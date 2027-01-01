use std::sync::{Arc, OnceLock};

pub(crate) fn init() -> temper_core::Result<()> {
    static INIT_ONCE: OnceLock<temper_core::Result<()>> = OnceLock::new();
    INIT_ONCE
        .get_or_init(|| {
            let bytes = std::sync::Arc::<[u8]>::from(vec![1u8, 2u8, 3u8]);
            MAGIC.set(bytes.clone()).unwrap_or_else(|_| panic!());
            Ok(())
        })
        .clone()
}

static MAGIC: OnceLock<Arc<[u8]>> = OnceLock::new();

pub fn magic() -> Arc<[u8]> {
    crate::support::initialized(|| MAGIC.get()).clone()
}

pub fn is_magic(bytes: Arc<[u8]>) -> bool {
    bytes.clone() == magic()
}
