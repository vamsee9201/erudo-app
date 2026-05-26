package com.erudo.app.data.db

import androidx.room.Dao
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.Query
import androidx.room.Update
import com.erudo.app.data.entity.UserStatsEntity
import kotlinx.coroutines.flow.Flow

@Dao
interface UserStatsDao {

    @Query("SELECT * FROM user_stats WHERE id = :id LIMIT 1")
    fun observe(id: String = UserStatsEntity.SINGLETON_ID): Flow<UserStatsEntity?>

    @Query("SELECT * FROM user_stats WHERE id = :id LIMIT 1")
    suspend fun get(id: String = UserStatsEntity.SINGLETON_ID): UserStatsEntity?

    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun upsert(stats: UserStatsEntity)

    @Update
    suspend fun update(stats: UserStatsEntity)
}
