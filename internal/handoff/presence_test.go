package handoff

import (
	"slices"
	"testing"
)

func TestPresenceNotifiesWhenAnOnlineDeviceStartsOrStopsReceiving(t *testing.T) {
	p := newPresence()
	const account = 1
	const target = "d:2"
	var refreshes, otherRefreshes int
	observe := func(key string, counter *int) *connection {
		return &connection{key: key, push: func(event string, _ any) {
			if event == "handoff:devices" {
				*counter += 1
			}
		}}
	}
	defer p.connect(account, observe("d:1", &refreshes))()
	defer p.connect(2, observe(target, &otherRefreshes))()
	refreshes, otherRefreshes = 0, 0
	connect := func(receives bool) func() {
		return p.connect(account, &connection{key: target, canReceive: receives, push: func(string, any) {}})
	}
	check := func(step string, online, receives bool, wantRefreshes int) {
		t.Helper()
		devices := p.online(account)
		i := slices.IndexFunc(devices, func(c connection) bool { return c.key == target })
		if (i >= 0) != online || (i >= 0 && devices[i].canReceive != receives) || refreshes != wantRefreshes || otherRefreshes != 0 {
			t.Errorf("%s: target index=%d, devices=%+v, refreshes=%d (want %d), other account refreshes=%d", step, i, devices, refreshes, wantRefreshes, otherRefreshes)
		}
	}
	idle := connect(false)
	check("first connection", true, false, 1)
	receiver := connect(true)
	check("first receiving connection", true, true, 2)
	secondReceiver := connect(true)
	check("another receiving connection", true, true, 2)
	receiver()
	check("another connection still receives", true, true, 2)
	secondReceiver()
	check("still online without a receiving connection", true, false, 3)
	secondReceiver()
	check("second disconnect does nothing", true, false, 3)
	idle()
	check("last connection leaves", false, false, 4)
}
