package com.tencent.kuikly.compose.foundation.lazy.layout

import com.tencent.kuikly.compose.foundation.ExperimentalFoundationApi
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertNotEquals

@OptIn(ExperimentalFoundationApi::class)
class LazyKeyCollisionTest {
    private class Rows(override val key: ((Int) -> Any)?) : LazyLayoutIntervalContent.Interval
    private class Content : LazyLayoutIntervalContent<Rows>() {
        override val intervals = MutableIntervalList<Rows>().apply {
            addInterval(1, Rows { "header" })
            addInterval(6, Rows { listOf("header", "662", "662", "662#2", "", "")[it] })
            addInterval(2, Rows(null))
            addInterval(1, Rows { "662" })
        }
    }

    @Test
    fun sameKeysWithinAndAcrossIntervalsKeepAllRows() {
        val content = Content()
        val viewport = NearestRangeKeyIndexMap(0..12, content)
        val keys = List(content.itemCount) { content.getKey(it) }
        assertEquals(content.itemCount, keys.toSet().size)
        assertEquals("header", keys[0])
        assertEquals("662", keys[2])
        assertEquals("662#2", keys[4])
        assertEquals(getDefaultLazyLayoutKey(7), keys[7])
        keys.forEachIndexed { i, key ->
            assertEquals(key, viewport.getKey(i))
            assertEquals(i, viewport.getIndex(key))
        }
    }

    @Test
    fun outOfOrderLookupsAndShiftingWindowsAgreeWithoutCrossListState() {
        val content = Content()
        val far = content.getKey(9)
        val first = NearestRangeKeyIndexMap(0..4, content)
        val second = NearestRangeKeyIndexMap(2..9, content)
        assertEquals(far, second.getKey(9))
        assertNotEquals(far, first.getKey(2))
        assertEquals(first.getKey(2), second.getKey(2))
        assertEquals(first.getKey(2), content.getKey(2))
        assertEquals("662", Content().getKey(2))
    }
}
