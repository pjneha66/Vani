package com.music.bitchord

import com.music.bitchord.data.AppUpdateChecker
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/**
 * Vani's identity is its own: application id, version, release asset naming
 * and update channel. These guard the fork's branding against an upstream
 * merge quietly turning any of it back into BitChord's (docs/UPSTREAM.md).
 */
class VaniBrandingTest {

    private fun release(vararg assetNames: String): JsonObject =
        Json.parseToJsonElement(
            """{"assets":[${assetNames.joinToString(",") { name ->
                """{"name":"$name","browser_download_url":"https://x/$name","state":"uploaded"}"""
            }}]}"""
        ) as JsonObject

    @Test
    fun `application id is Vani's own and installs beside BitChord`() {
        // Dev and prod both live under com.teamflocks.vani (prod: com.teamflocks.vani,
        // dev: com.teamflocks.vani.dev), so neither ever replaces a BitChord install.
        assertTrue(
            "unexpected applicationId ${BuildConfig.APPLICATION_ID}",
            BuildConfig.APPLICATION_ID == "com.teamflocks.vani" ||
                BuildConfig.APPLICATION_ID == "com.teamflocks.vani.dev",
        )
    }

    @Test
    fun `release asset prefix is Vani-`() {
        assertEquals("Vani-", BuildConfig.UPDATE_APK_PREFIX)
        assertEquals("1.0.0", BuildConfig.VERSION_NAME)
    }

    @Test
    fun `updater only offers Vani APKs, never upstream BitChord ones`() {
        val picked = AppUpdateChecker.selectUpdateApk(
            release("BitChord-v1.12.apk", "BitChord-v1.12_arm64-v8a.apk"),
            listOf("arm64-v8a"),
            BuildConfig.UPDATE_APK_PREFIX,
        )
        assertNull("an upstream APK must not be offered as an update", picked)
    }

    @Test
    fun `updater picks the Vani split for this ABI`() {
        val picked = AppUpdateChecker.selectUpdateApk(
            release("Vani-v1.0.0.apk", "Vani-v1.0.0_arm64-v8a.apk"),
            listOf("arm64-v8a"),
            BuildConfig.UPDATE_APK_PREFIX,
        )
        assertEquals("Vani-v1.0.0_arm64-v8a.apk", picked?.name)
    }

    @Test
    fun `same package only - a BitChord APK is refused`() {
        assertEquals(true, AppUpdateChecker.isExpectedPackage("com.teamflocks.vani", "com.teamflocks.vani"))
        assertEquals(false, AppUpdateChecker.isExpectedPackage("com.music.bitchord", "com.teamflocks.vani"))
        assertEquals(false, AppUpdateChecker.isExpectedPackage("com.teamflocks.vani", "com.teamflocks.vani.dev"))
    }
}
