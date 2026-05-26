package com.erudo.app.data.db

import androidx.room.Database
import androidx.room.RoomDatabase
import androidx.room.TypeConverters
import com.erudo.app.data.entity.CardEntity
import com.erudo.app.data.entity.FeedbackEntity
import com.erudo.app.data.entity.InterestEntity
import com.erudo.app.data.entity.UserStatsEntity

@Database(
    entities = [
        CardEntity::class,
        UserStatsEntity::class,
        FeedbackEntity::class,
        InterestEntity::class,
    ],
    version = 1,
    exportSchema = false,
)
@TypeConverters(Converters::class)
abstract class ErudoDatabase : RoomDatabase() {
    abstract fun cardDao(): CardDao
    abstract fun userStatsDao(): UserStatsDao
    abstract fun feedbackDao(): FeedbackDao
    abstract fun interestDao(): InterestDao

    companion object {
        const val DB_NAME = "erudo.db"
    }
}
