package main

import (
	"crypto/sha256"
	"encoding/hex"
	"encoding/json"
	"errors"
	"fmt"
	"os"
	"path/filepath"
	"strings"
)

func (app launcher) mountTemplatePath(workspace string) string {
	sum := sha256.Sum256([]byte(workspace))
	return filepath.Join(filepath.Dir(app.runtimeDir), "templates", hex.EncodeToString(sum[:])+".json")
}

func (app launcher) loadMountTemplate(workspace string) ([]string, error) {
	data, err := os.ReadFile(app.mountTemplatePath(workspace))
	if errors.Is(err, os.ErrNotExist) {
		return nil, nil
	}
	if err != nil {
		return nil, err
	}
	var mounts []string
	if err := json.Unmarshal(data, &mounts); err != nil {
		return nil, fmt.Errorf("read mount template: %w", err)
	}
	return mounts, nil
}

func (app launcher) saveMountTemplate(workspace string, mounts []string) error {
	saved := make([]string, len(mounts))
	for i, mount := range mounts {
		parts := strings.SplitN(mount, ":", 2)
		if len(parts) == 2 && !filepath.IsAbs(parts[0]) {
			parts[0] = filepath.Join(workspace, parts[0])
		}
		saved[i] = strings.Join(parts, ":")
	}
	data, err := json.Marshal(saved)
	if err != nil {
		return err
	}
	path := app.mountTemplatePath(workspace)
	if err := os.MkdirAll(filepath.Dir(path), 0700); err != nil {
		return err
	}
	f, err := os.CreateTemp(filepath.Dir(path), ".mount-template-*")
	if err != nil {
		return err
	}
	defer os.Remove(f.Name())
	if _, err := f.Write(data); err != nil {
		f.Close()
		return err
	}
	if err := f.Close(); err != nil {
		return err
	}
	return os.Rename(f.Name(), path)
}
