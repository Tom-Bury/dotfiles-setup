package sandbox

import (
	"context"
	"fmt"
	"io"
	"os"
	"os/exec"
	"strings"
	"time"
)

// TaskClient runs non-interactive sandbox commands for a task.
type TaskClient struct {
	Name      string
	Workspace string
	Log       io.Writer
}

func (c TaskClient) command(ctx context.Context, out io.Writer, args ...string) error {
	cmd := exec.CommandContext(ctx, "sbx", append([]string{"--no-input"}, args...)...)
	cmd.Env = append(os.Environ(), "GIT_TERMINAL_PROMPT=0")
	cmd.Stdout, cmd.Stderr = out, c.Log
	cmd.WaitDelay = time.Second
	if err := cmd.Run(); err != nil {
		return fmt.Errorf("sbx: %w", err)
	}
	return nil
}

// AllowDomains adds sandbox-specific network rules.
func (c TaskClient) AllowDomains(ctx context.Context, domains []string) error {
	if len(domains) == 0 {
		return nil
	}
	return c.command(ctx, c.Log, "policy", "allow", "network", "--sandbox", c.Name, strings.Join(domains, ","))
}

// Exec runs a command in the task workspace.
func (c TaskClient) Exec(ctx context.Context, out io.Writer, args ...string) error {
	return c.command(ctx, out, append([]string{"exec", "-w", c.Workspace, c.Name}, args...)...)
}

// Remove forcibly removes the task sandbox.
func (c TaskClient) Remove(ctx context.Context) error {
	return c.command(ctx, c.Log, "rm", "--force", c.Name)
}
