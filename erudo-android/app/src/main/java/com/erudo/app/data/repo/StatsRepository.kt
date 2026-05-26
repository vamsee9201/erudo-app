package com.erudo.app.data.repo

import com.erudo.app.data.db.UserStatsDao
import com.erudo.app.data.entity.UserStatsEntity
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map

class StatsRepository(
    private val dao: UserStatsDao,
) {
    fun observe(): Flow<UserStatsEntity> = dao.observe().map {
        it ?: UserStatsEntity(UserStatsEntity.SINGLETON_ID)
    }

    suspend fun get(): UserStatsEntity =
        dao.get() ?: UserStatsEntity(UserStatsEntity.SINGLETON_ID).also { dao.upsert(it) }

    suspend fun upsert(stats: UserStatsEntity) = dao.upsert(stats)
}
