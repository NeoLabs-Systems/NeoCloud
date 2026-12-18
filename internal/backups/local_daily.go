package backups

import (
	"context"
	"time"
)

const (
	localDailyMinAge = 23 * time.Hour
)

func localDailySnapshotDue(root string, now time.Time) (bool, error) {
	items, err := listLocalSnapshots(root, SnapshotDaily)
	if err != nil {
		return false, err
	}
	if len(items) == 0 {
		return true, nil
	}
	return now.Sub(items[0].created) >= localDailyMinAge, nil
}

// createLocalDailySnapshot is the fallback while no target is scheduled: it
// undoes database damage, not the loss of the disk.
func (r *Runner) createLocalDailySnapshot(ctx context.Context, now time.Time) error {
	_, err := r.CreateLocalSnapshot(ctx, SnapshotDaily, now)
	return err
}
