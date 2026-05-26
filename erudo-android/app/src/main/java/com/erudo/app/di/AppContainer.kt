package com.erudo.app.di

import android.content.Context
import androidx.room.Room
import com.erudo.app.data.db.ErudoDatabase
import com.erudo.app.data.prefs.SeedPrefs
import com.erudo.app.data.repo.CardRepository
import com.erudo.app.data.repo.StatsRepository
import com.erudo.app.data.seed.SeedService
import com.erudo.app.domain.XPService

class AppContainer(context: Context) {
    private val appContext = context.applicationContext

    private val database: ErudoDatabase = Room.databaseBuilder(
        appContext, ErudoDatabase::class.java, ErudoDatabase.DB_NAME
    )
        .fallbackToDestructiveMigration(dropAllTables = true)
        .build()

    private val seedPrefs = SeedPrefs(appContext)

    val cardRepository = CardRepository(database.cardDao(), database.feedbackDao())
    val statsRepository = StatsRepository(database.userStatsDao())

    val xpService = XPService(statsRepository, cardRepository)
    val seedService = SeedService(appContext, database.cardDao(), seedPrefs)
}
