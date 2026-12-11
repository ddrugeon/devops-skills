# DevOps Skills for Claude

A collection of Claude skills dedicated to DevOps, designed to make the daily work of SREs (Site Reliability Engineers) easier.

## Description

This project brings together custom skills for Claude Code and OpenCode, enabling automation and acceleration of common DevOps tasks:

- Analysis and debugging of Kubernetes configurations
- Generation of manifests and templates
- Incident diagnosis and troubleshooting
- Log and metrics analysis
- Infrastructure as code management (Terraform, Ansible, etc.)
- Security best practices and compliance

The skills follow the open [Agent Skills](https://agentskills.io) standard, compatible with multiple AI tools.

## Available skills

| Skill | Description | Version |
| ----- | ----------- | ------- |
| [ansible-auditor](skills/ansible-auditor/SKILL.md) | Comprehensive Ansible role auditor based on Red Hat Automation Good Practices. Analyzes roles across 59 rules covering security, structure, modules, tasks, genericity, reusability, and Molecule tests. | 0.1.0 |
| [zabbix-template-generator](skills/zabbix-template-generator/SKILL.md) | Generates complete, importable Zabbix 7.0 YAML templates from Prometheus metrics endpoints. Covers counters, gauges, histograms, summaries, and production-validated preprocessing pipelines. | 0.1.0 |
| [zabbix-runbook-generator](skills/zabbix-runbook-generator/SKILL.md) | Generates a complete operational runbook in French (Markdown) from a Zabbix 7.0 YAML template. Documents items, triggers with diagnostic procedures, and post-configuration verification steps. | 0.1.0 |
| [velero-inspector](skills/velero-inspector/SKILL.md) | Inspects and troubleshoots Kubernetes Velero backups with read-only diagnostics. Lists backups, inspects backup details, and diagnoses failures (stuck backups, storage errors, RBAC issues, resource constraints, volume snapshot failures). | 0.1.0 |

## Prerequisites

Some skills require external tools to be installed. Below are the installation instructions for each skill's dependencies.

### ansible-auditor

This skill uses three linting tools for automated analysis.

#### With mise (Recommended)

[mise](https://mise.jdx.dev/) is a polyglot tool version manager that simplifies tool installation and version management.

```bash
# Install mise (if not already installed)
curl https://mise.run | sh

# Install the tools
mise use -g pipx:yamllint
mise use -g pipx:ansible-lint
mise use -g pipx:checkov
```

Or add to your project's `.mise.toml`:

```toml
[tools]
"pipx:yamllint" = "latest"
"pipx:ansible-lint" = "latest"
"pipx:checkov" = "latest"
```

Then run:

```bash
mise install
```

#### With pip/pipx

```bash
# Install all tools with pip
pip install yamllint ansible-lint checkov

# Or with pipx (recommended for CLI tools)
pipx install yamllint
pipx install ansible-lint
pipx install checkov
```

| Tool | Purpose | Documentation |
| ---- | ------- | ------------- |
| [yamllint](https://yamllint.readthedocs.io/) | YAML syntax validation | [Rules](https://yamllint.readthedocs.io/en/stable/rules.html) |
| [ansible-lint](https://ansible.readthedocs.io/projects/lint/) | Ansible best practices | [Rules](https://ansible.readthedocs.io/projects/lint/rules/) |
| [checkov](https://www.checkov.io/) | Security and compliance scanning | [Policies](https://www.checkov.io/5.Policy%20Index/ansible.html) |

**Note**: If a tool is not installed, the skill will indicate it in the audit report and continue with the other available tools.

### velero-inspector

This skill provides read-only inspection and diagnostics for Kubernetes Velero backups. It requires:

- **velero** CLI installed locally and in PATH
- **kubectl** configured with access to the Kubernetes cluster where Velero is deployed
- Velero must be installed in the `velero` namespace (standard deployment)

The skill uses these tools to:

- Query backup status and details
- Inspect pod logs and resource usage
- Check storage location and snapshot provider status
- Verify RBAC permissions
- Diagnose root causes of backup failures

#### Installation with mise (Recommended)

```bash
mise use -g velero
mise use -g kubectl
```

Or manually:

```bash
# Install velero CLI
curl -L https://github.com/vmware-tanzu/velero/releases/download/v1.13.2/velero-v1.13.2-linux-amd64.tar.gz | tar xz
sudo mv velero-v1.13.2-linux-amd64/velero /usr/local/bin/

# kubectl is usually already installed with your cloud provider CLI
```

**Note**: This skill is read-only and performs diagnostic operations only. It does not create, delete, or modify backups.

## Installation

### Claude Code

#### From Plugin Marketplace (Recommended)

Add this repository as a Claude Code plugin marketplace and install the skills:

```bash
# Add the marketplace
/plugin marketplace add ddrugeon/devops-skills

# Install the plugin
/plugin install devops-skills@ddrugeon

```

#### Manually

**Global installation** (available in all your projects):

```bash
# Clone the repository
git clone https://github.com/ddrugeon/devops-skills.git

# Copy skills to your personal directory
cp -r devops-skills/skills-plugin/skills/* ~/.claude/skills/
```

**Per-project installation** (available only in a specific project):

```bash
# From your project root
cp -r devops-skills/skills-plugin/skills/* .claude/skills/
```

### OpenCode

OpenCode looks for skills in multiple locations, in order of priority:

1. `.opencode/skills/<name>/SKILL.md` (local project)
2. `~/.config/opencode/skills/<name>/SKILL.md` (global)
3. `.claude/skills/<name>/SKILL.md` (Claude compatible, local project)
4. `~/.claude/skills/<name>/SKILL.md` (Claude compatible, global)

**Global installation**:

```bash
# Option 1: OpenCode directory
cp -r devops-skills/skills-plugin/skills/* ~/.claude/skills/

# Option 2: Claude directory (compatible with both tools)
cp -r devops-skills/skills-plugin/skills/* .claude/skills/
```

**Per-project installation**:

```bash
# From your project root
cp -r /path/to/devops-skills/skills-plugin/skills/* .opencode/skills/
# or
cp -r /path/to/devops-skills/skills-plugin/skills/* .claude/skills/
```

## Usage

Once installed, skills can be:

- **Automatically invoked** by Claude when the context matches the description
- **Manually invoked** with `/skill-name` in Claude Code or OpenCode

## Contributing

Contributions are welcome. Feel free to open an issue or a pull request.

## License

This project is distributed under the MIT License. See the [LICENSE](LICENSE) file for more details.

## References

- [Claude Code Skills Documentation](https://code.claude.com/docs/en/skills)
- [OpenCode Agent Skills Documentation](https://opencode.ai/docs/skills)
- [Agent Skills Standard](https://agentskills.io)
