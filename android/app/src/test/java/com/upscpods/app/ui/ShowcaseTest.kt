package com.upscpods.app.ui

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class ShowcaseTest {
    @Test fun gardenStagesByTopicsLit() {
        assertEquals(GardenStage.SEED, GardenStage.of(0))
        assertEquals(GardenStage.SPROUT, GardenStage.of(1))
        assertEquals(GardenStage.SPROUT, GardenStage.of(9))
        assertEquals(GardenStage.SAPLING, GardenStage.of(10))
        assertEquals(GardenStage.YOUNG_TREE, GardenStage.of(30))
        assertEquals(GardenStage.BANYAN, GardenStage.of(59))
        assertEquals(GardenStage.BANYAN, GardenStage.of(80))
        assertNull(GardenStage.BANYAN.next)
        assertEquals(GardenStage.SAPLING, GardenStage.SPROUT.next)
    }

    @Test fun timeInvestedReadsInMinutesThenHours() {
        assertEquals("0 min", TimeInvested.label(0, false))
        assertEquals("59 min", TimeInvested.label(59, false))
        assertEquals("1 h 5 min", TimeInvested.label(65, false))
        assertEquals("2 घंटे 0 मिनट", TimeInvested.label(120, true))
    }

    @Test fun firstWeekHasSevenStepsInOrder() {
        assertEquals(7, WeekStep.entries.size)
        assertEquals(WeekStep.CHAI, WeekStep.entries.first())
        assertEquals(WeekStep.WEEK, WeekStep.entries.last())
    }
}
