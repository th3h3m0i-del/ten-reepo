package dev.bosz.ceilingcanvas.proposal

import dev.bosz.ceilingcanvas.model.NodeId
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class ProposalTest {
    @Test
    fun proposalStoresBaseAndOrderedOperations() {
        val base = ProposalBase("ctx-sha256:abc", "sha256:def")
        val operations = listOf(
            MoveOperation(NodeRef.ExistingId(NodeId("n1")), 12f, 24f),
            DeleteOperation(NodeRef.ScenarioAlias("hero")),
        )
        val proposal = ProposalV1(base, operations)

        assertEquals(base, proposal.base)
        assertEquals(2, proposal.operations.size)
        assertTrue(proposal.operations[0] is MoveOperation)
        assertTrue(proposal.operations[1] is DeleteOperation)
    }

    @Test
    fun nodeReferencesKeepExistingIdsSeparateFromAliases() {
        val id = NodeRef.ExistingId(NodeId("n42"))
        val alias = NodeRef.ScenarioAlias("new-card")

        assertEquals(NodeId("n42"), id.id)
        assertEquals("new-card", alias.alias)
        assertTrue(id != alias)
    }
}
