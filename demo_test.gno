package tavernledger

import (
    "testing"
    testutils "gno.land/p/nt/testutils/v0"
    uassert "gno.land/p/nt/uassert/v0"
)

// TestDemoBehavior exercises real realm functions in the local Gno VM.
// Restore state so this walkthrough cannot affect the existing test suite.
func TestDemoBehavior(cur realm, t *testing.T) {
    oldPatrons, oldNames, oldCheckins := patrons, nameToAddr, checkinAt
    patrons = make(map[string]*Patron)
    nameToAddr = make(map[string]string)
    checkinAt = make(map[string]int64)
    defer func() {
        patrons, nameToAddr, checkinAt = oldPatrons, oldNames, oldCheckins
    }()
    addr := testutils.TestAddress("demo-patron")
    testing.SetRealm(testing.NewUserRealm(addr))
    Register(cross(cur), "DemoPatron")
    name, coins, completed, level := GetPatron(addr.String())
    println("REGISTER:", name, "coins=", coins, "quests=", completed, "level=", level)
    uassert.Equal(t, int64(10), coins)
    CompleteCheckin(cross(cur))
    _, coins, completed, _ = GetPatron(addr.String())
    println("CHECKIN: coins=", coins, "quests=", completed, "can-checkin=", CanCheckin(addr.String()))
    uassert.Equal(t, int64(15), coins)
    uassert.False(t, CanCheckin(addr.String()))
    q := mustQuest("riddle-sphinx")
    defer func() { delete(q.SolvedBy, addr.String()) }()
    correct := AnswerRiddle(cross(cur), "riddle-sphinx", "  Piano ")
    _, coins, completed, level = GetPatron(addr.String())
    println("RIDDLE: correct=", correct, "coins=", coins, "quests=", completed, "level=", level)
    uassert.True(t, correct)
    uassert.Equal(t, int64(40), coins)
    uassert.Equal(t, 2, completed)
    wrong := AnswerRiddle(cross(cur), "riddle-shadows", "a cat")
    println("WRONG ANSWER: accepted=", wrong)
    uassert.False(t, wrong)
    println("LOCAL RENDER (not testnet state):")
    println(Render(""))
}
