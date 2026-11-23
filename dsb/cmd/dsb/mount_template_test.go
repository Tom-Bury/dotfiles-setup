package main

import (
	"os"
	"path/filepath"
	"reflect"
	"testing"
)

func TestMountTemplate(t *testing.T) {
	app := launcherWithFakeSbx(t)
	workspace := canonicalTestDir(t)
	mounts := []string{"relative:/mnt/relative:ro", "/tmp:/mnt/tmp"}
	if err := app.saveMountTemplate(workspace, mounts); err != nil {
		t.Fatal(err)
	}
	got, err := app.loadMountTemplate(workspace)
	if err != nil {
		t.Fatal(err)
	}
	want := []string{filepath.Join(workspace, "relative") + ":/mnt/relative:ro", mounts[1]}
	if !reflect.DeepEqual(got, want) {
		t.Fatalf("got %v, want %v", got, want)
	}
	other, err := app.loadMountTemplate(canonicalTestDir(t))
	if err != nil || len(other) != 0 {
		t.Fatalf("other workspace: %v, %v", other, err)
	}
	if err := os.WriteFile(app.mountTemplatePath(workspace), []byte("{"), 0600); err != nil {
		t.Fatal(err)
	}
	if _, err := app.loadMountTemplate(workspace); err == nil {
		t.Fatal("accepted malformed template")
	}
}
