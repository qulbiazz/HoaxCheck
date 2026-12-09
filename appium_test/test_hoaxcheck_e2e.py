"""Black-box End-to-End (E2E) test suite for the HoaxCheck Android APK via Appium UiAutomator2."""

import os
import pytest
from appium import webdriver
from appium.options.android import UiAutomator2Options
from appium.webdriver.common.appiumby import AppiumBy
from selenium.webdriver.support import expected_conditions as EC
from selenium.webdriver.support.ui import WebDriverWait

APPIUM_URL = os.getenv("APPIUM_SERVER_URL", "http://127.0.0.1:4723")
DEVICE_NAME = os.getenv("ANDROID_DEVICE_NAME", "emulator-5554")
APK_PATH = os.getenv("HOAXCHECK_APK_PATH", "")
TEST_EMAIL = os.getenv("HOAXCHECK_EMAIL", "")
TEST_PASSWORD = os.getenv("HOAXCHECK_PASSWORD", "")

APP_PACKAGE = "com.example.hoaxcheck_app"
APP_ACTIVITY = "com.example.hoaxcheck_app.MainActivity"
DEFAULT_TIMEOUT = 15


def build_options() -> UiAutomator2Options:
    """Create UiAutomator2 capabilities for the HoaxCheck Android app."""
    options = UiAutomator2Options()
    options.platform_name = "Android"
    options.automation_name = "UiAutomator2"
    options.device_name = DEVICE_NAME
    options.app_package = APP_PACKAGE
    options.app_activity = APP_ACTIVITY
    options.auto_grant_permissions = True
    options.no_reset = False
    if APK_PATH:
        options.app = APK_PATH
    return options


def wait_for_text(driver: webdriver.Remote, text: str, timeout: int = DEFAULT_TIMEOUT):
    """Wait until a Flutter Accessibility/Android node matching `text` is visible."""
    xpath = (
        f'//*[@content-desc="{text}" or @text="{text}" '
        f'or contains(@content-desc, "{text}") or contains(@text, "{text}")]'
    )
    return WebDriverWait(driver, timeout).until(
        EC.presence_of_element_located((AppiumBy.XPATH, xpath))
    )


def tap_by_text(driver: webdriver.Remote, text: str, timeout: int = DEFAULT_TIMEOUT) -> None:
    """Locate an element by visible text/content-desc and tap it."""
    element = wait_for_text(driver, text, timeout=timeout)
    element.click()


@pytest.fixture(scope="module")
def driver():
    """Initialize and tear down the Appium Android WebDriver session."""
    drv = webdriver.Remote(APPIUM_URL, options=build_options())
    yield drv
    drv.quit()


def test_01_onboarding_lewati_navigates_to_login(driver: webdriver.Remote):
    """Verify cold start moves from Splash -> Onboarding -> LoginPage when tapping Lewati."""
    tap_by_text(driver, "Lewati", timeout=20)
    masuk_btn = wait_for_text(driver, "Masuk", timeout=10)
    assert masuk_btn is not None


def test_02_login_empty_form_shows_validation(driver: webdriver.Remote):
    """Verify submitting empty login form displays field validation messages."""
    tap_by_text(driver, "Masuk")
    email_err = wait_for_text(driver, "Email tidak boleh kosong", timeout=8)
    pass_err = wait_for_text(driver, "Password tidak boleh kosong", timeout=8)
    assert email_err is not None
    assert pass_err is not None


@pytest.mark.skipif(
    not (TEST_EMAIL and TEST_PASSWORD),
    reason="Set HOAXCHECK_EMAIL and HOAXCHECK_PASSWORD to run authenticated Appium E2E tests.",
)
def test_03_login_and_navigate_tabs(driver: webdriver.Remote):
    """Verify full login flow and bottom navigation across Deteksi, Riwayat, Profile, Beranda."""
    fields = driver.find_elements(AppiumBy.CLASS_NAME, "android.widget.EditText")
    assert len(fields) >= 2
    fields[0].click()
    fields[0].send_keys(TEST_EMAIL)
    fields[1].click()
    fields[1].send_keys(TEST_PASSWORD)

    tap_by_text(driver, "Masuk")
    wait_for_text(driver, "Aksi Cepat", timeout=20)

    for tab_label in ("Deteksi", "Riwayat", "Profile", "Beranda"):
        tap_by_text(driver, tab_label)
        assert wait_for_text(driver, tab_label, timeout=8) is not None


@pytest.mark.skipif(
    not (TEST_EMAIL and TEST_PASSWORD),
    reason="Set HOAXCHECK_EMAIL and HOAXCHECK_PASSWORD to run authenticated Appium E2E tests.",
)
def test_04_hoax_detection_end_to_end(driver: webdriver.Remote):
    """Verify submitting provocative text on Deteksi opens Detail Analisis with hoax status."""
    tap_by_text(driver, "Deteksi")
    input_box = WebDriverWait(driver, DEFAULT_TIMEOUT).until(
        EC.presence_of_element_located((AppiumBy.CLASS_NAME, "android.widget.EditText"))
    )
    input_box.click()
    input_box.send_keys(
        "AWAS DARURAT! Pemerintah bagikan saldo dana gratis klik bit.ly/klaim-dana sebarkan!"
    )

    tap_by_text(driver, "Periksa Sekarang")
    assert wait_for_text(driver, "Detail Analisis", timeout=20) is not None
    assert wait_for_text(driver, "Terindikasi Hoaks", timeout=10) is not None
