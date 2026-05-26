package com.erudo.app.data.prefs

import android.content.Context
import androidx.datastore.preferences.core.edit
import androidx.datastore.preferences.core.intPreferencesKey
import androidx.datastore.preferences.preferencesDataStore
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.flow.map

private val Context.dataStore by preferencesDataStore(name = "erudo_prefs")

class SeedPrefs(private val context: Context) {
    private val seedVersionKey = intPreferencesKey("seed_version")

    suspend fun getSeedVersion(): Int =
        context.dataStore.data.map { it[seedVersionKey] ?: 0 }.first()

    suspend fun setSeedVersion(version: Int) {
        context.dataStore.edit { it[seedVersionKey] = version }
    }
}
