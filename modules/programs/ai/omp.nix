{ ... }:
{
  home-manager.sharedModules = [
    (
      { lib, pkgs, ... }:
      let
        ompSettings = {
          setupVersion = 3;

          disabledProviders = [
            "amd-account-1"
            "amd-account-2"
            "amd-account-3"
            "amd-account-4"
            "cliproxy"
          ];
          modelProviderOrder = [
            "openai-codex"
            "anthropic"
          ];
          modelRoleStorage = "global";
          modelPreset = "daily";
          modelPresets = {
            daily = {
              defaultThinkingLevel = "auto";
              modelRoles.default = "openai-codex/gpt-6.3-astra:auto";
            };
            deep = {
              defaultThinkingLevel = "high";
              modelRoles = {
                default = "openai-codex/gpt-6.3-astra:high";
                task = "openai-codex/gpt-6.3-astra:high";
                plan = "openai-codex/gpt-6.3-astra:xhigh";
                smol = "openai-codex/gpt-6.2-sol:medium";
                scout = "openai-codex/gpt-6.3-astra:medium";
              };
            };
            economy = {
              defaultThinkingLevel = "low";
              modelRoles.default = "openai-codex/gpt-6.3-astra:low";
              modelRoles.smol = "openai-codex/gpt-6.1-terra:low";
              modelRoles.scout = "openai-codex/gpt-6.1-terra:medium";
            };
          };
          modelRoles = {
            default = "openai-codex/gpt-6.3-astra:auto";
            slow = "openai-codex/gpt-6.3-astra:xhigh";
            plan = "openai-codex/gpt-6.3-astra:high";
            smol = "openai-codex/gpt-6.2-sol:low";
            scout = "openai-codex/gpt-6.2-sol:medium";
            task = "openai-codex/gpt-6.3-astra:medium";
            vision = "openai-codex/gpt-6.1-terra:high";
            commit = "openai-codex/gpt-6-luna:low";
            tiny = "openai-codex/gpt-6-luna:low";
            memory = "openai-codex/gpt-6-luna:low";
            widget = "openai-codex/gpt-6-luna:low";
            judge = "zen-free/jev-1.13-free";
            advisor = "openai-codex/gpt-6.3-astra:high";
            image = "openai-codex/gpt-image-2";
          };
          advisor.enabled = false;
          prewalk.auto = "off";

          theme = {
            dark = "dark-github";
            light = "light";
          };
          symbolPreset = "nerd";
          colorBlindMode = false;
          composer = {
            predictions = true;
            shape = "band";
            tokenRate = true;
            recallClearedDrafts = true;
          };
          statusLine = {
            preset = "full";
            separator = "powerline-thin";
            contextLine = "embedded";
            sessionAccent = true;
            transparent = false;
            compactThinkingLevel = false;
            showHookStatus = true;
          };
          display = {
            shimmer = "classic";
            pinnedAgents = "full";
            smoothStreaming = true;
            toolActivity = "detailed";
            showTokenUsage = true;
            showTurnTime = true;
            cacheMissMarker = true;
            collapseCompacted = true;
          };
          terminal = {
            showImages = true;
            showProgress = false;
          };
          images = {
            blockImages = false;
            describeForTextModels = true;
            urls = {
              enabled = false;
              backends = [
                "provider-files"
                "tailscale"
                "cloudflared"
                "litterbox"
              ];
              bindHost = "127.0.0.1";
            };
          };
          tui = {
            maxInlineImageColumns = 100;
            maxInlineImageRows = 20;
            maxInlineImages = 8;
            resizeScrollback = "rebuild";
            textSizing = true;
            renderMermaid = true;
            reactions = true;
            codexResetFireworks = true;
            titleState = true;
            titleSpinner = "braille";
            hyperlinks = "always";
            mouse = false;
            tight = false;
            imeSafeCursor = false;
          };
          showHardwareCursor = true;
          textVerbosity = "low";

          defaultThinkingLevel = "auto";
          temperature = -1;
          presencePenalty = -1;
          repetitionPenalty = -1;
          provider.appendOnlyContext = "auto";
          find.enabled = "auto";
          hideThinkingBlock = false;
          proseOnlyThinking = true;
          omitThinking = true;
          externalThinking = false;
          model = {
            loopGuard = {
              enabled = true;
              checkAssistantContent = true;
              toolCallReminder = true;
            };
            toolCallLoopGuard = {
              enabled = true;
              threshold = 5;
              exemptTools = [ "hub" ];
            };
          };
          providers = {
            tinyModelDevice = "default";
            tinyModelDtype = "default";
            anthropic.serverSideFallback = true;
            # At the Claude session (5h) wall, continue at low priority on weekly quota
            # instead of falling back to another provider.
            anthropic.slowMode = "auto";
            autoThinkingMaxEffort = "xhigh";
            openai-codex = {
              codeMode = "auto";
              # Account has no Daybreak (cyber) access; opt out explicitly.
              daybreak = false;
            };
            webSearchTimeoutSeconds = 60;
            antigravityEndpoint = "auto";
            fetch = "auto";
            openaiWebsockets = "auto";
            cacheWarming = "streaming";
            cacheRetention = "short";
            openrouterVariant = "default";
            streamFirstEventTimeoutSeconds = -1;
            streamIdleTimeoutSeconds = -1;
            fireworksTier = "standard";
          };
          tier = {
            openai = "none";
            anthropic = "none";
            google = "flex";
            # Keep /fast from fanning out to every subagent.
            subagent = "none";
          };
          inlineToolDescriptors = "auto";
          includeModelInPrompt = true;
          includeWorkspaceTree = false;
          skillful = true;
          personality = "pragmatic";

          retry = {
            enabled = true;
            maxRetries = 3;
            waitForUsageReset = false;
            modelFallback = true;
            usageAwareFallback = true;
            # Switch away only when quota is fully exhausted, so slowMode can engage at the wall.
            usageReservePct = 0;
            usageReservePolicy = "auto";
            fallbackOn = "usage-limit";
            fallbackChains =
              let
                opus = [ "anthropic/claude-opus-5-5" ];
                sonnet = [ "anthropic/claude-sonnet-5-5:low" ];
              in
              {
                default = opus;
                smol = [ "anthropic/claude-sonnet-5-5:medium" ];
                scout = [ "anthropic/claude-sonnet-5-5:medium" ];
                task = opus;
                slow = opus;
                plan = opus;
                vision = [ "anthropic/claude-sonnet-5-5:medium" ];
                commit = sonnet;
                advisor = opus;
                image = [ ];
                judge = [ ];
                memory = sonnet;
                tiny = sonnet;
                widget = sonnet;
              };
            rateLimitWalksChain = true;
            fallbackRevertPolicy = "cooldown-expiry";
          };

          loop = {
            mode = "prompt";
            conditionTimeoutMs = 30000;
          };
          doubleEscapeAction = "rewind";
          treeFilterMode = "default";
          autocompleteMaxVisible = 10;
          emojiAutocomplete = true;
          paste.largeMenuThreshold = 100;
          tools = {
            approval = { };
            approvalMode = "yolo";
            # Spill large outputs to recoverable artifacts instead of filling context.
            artifactSpillThreshold = 20;
            artifactTailBytes = 5;
            artifactHeadBytes = 5;
            outputMaxColumns = 768;
            artifactTailLines = 120;
            intentTracing = true;
            abortOnFabricatedResult = true;
            speculativeExecution = {
              enabled = false;
              maxInFlight = 2;
            };
            maxTimeout = 0;
            xdev = true;
            xdevDocs = "catalog";
            xdevInlineDevices = [ ];
          };
          completion.notify = "on";
          error.notify = "on";
          ask = {
            timeout = 0;
            notify = "on";
            enabled = true;
          };
          recap = {
            enabled = false;
            idleSeconds = 240;
          };
          speech = {
            enabled = false;
            mode = "assistant";
            enhanced = false;
            voice = "harper";
          };
          stt = {
            enabled = false;
            submitTrigger = "never";
          };
          collab = {
            relayUrl = "wss://my.omp.sh";
            webUrl = "";
            displayName = "";
            autoStart = "off";
          };
          share = {
            serverUrl = "https://my.omp.sh/s";
            store = "blob";
            redactSecrets = true;
          };
          stream.serverUrl = "https://live.omp.sh";
          magicKeywords = {
            enabled = true;
            ultrathink = true;
            orchestrate = true;
            workflow = true;
          };
          startup = {
            quiet = false;
            showSplash = false;
            setupWizard = true;
            checkUpdate = false;
            changelogMode = "summary";
          };
          update.channel = "stable";
          marketplace.autoUpdate = "off";
          autoResume = false;
          power.sleepPrevention = "idle";
          features.unexpectedStopDetection = "smart";
          git.enabled = true;

          contextPromotion.enabled = false;
          extendedContext = false;
          branchSummary.enabled = false;
          compaction = {
            enabled = true;
            experimentalContextManagement = false;
            midTurnEnabled = true;
            methodOrder = [
              "remote"
              "handoff"
              "soft"
              "shake"
              "snapcompact"
            ];
            # Reserve-based default (~85%) for small windows; fixed triggers for the big ones.
            thresholdPercent = -1;
            # Exact keys only: a fixed trigger past a model's window opens its pricier
            # extended window (e.g. Haiku 5.5 above 100K), so never use "anthropic/*".
            modelThresholds = {
              "anthropic-api/claude-opus-5-5" = "f650000";
              "anthropic-api/claude-sonnet-5-5" = "f650000";
              "anthropic-api/claude-fable-5-2" = "f650000";
              "anthropic/claude-opus-5-5" = "f650000";
              "anthropic/claude-sonnet-5-5" = "f650000";
              "anthropic/claude-fable-5-2" = "f650000";
              "openai-codex/gpt-6.1-sol" = "f450000";
              "openai-codex/gpt-6.2-sol" = "f450000";
            };
            thresholdTokens = -1;
            handoffSaveToDisk = false;
            remoteStreamingV2Enabled = true;
            asyncEnabled = true;
            idleEnabled = false;
            idleThresholdTokens = 200000;
            idleTimeoutSeconds = 600;
            supersedeReads = true;
            dropUseless = true;
          };
          ttsr = {
            enabled = true;
            contextMode = "discard";
            interruptMode = "always";
            repeatMode = "once";
            repeatGap = 10;
            builtinRules = true;
          };
          snapcompact = {
            systemPrompt = "none";
            toolResults = false;
            shape = "auto";
          };

          memory.backend = "mnemopi";
          autolearn = {
            enabled = true;
            autoContinue = false;
          };
          mnemopi = {
            injectionTokenLimit = 3000;
            recallLimit = 6;
            recallRelevance = "auto";
            scoping = "per-project";
            embeddingVariant = "multilingual";
            autoRecall = true;
            autoRetain = true;
            polyphonicRecall = true;
            enhancedRecall = true;
            proactiveLinking = true;
            noEmbeddings = false;
            llmMode = "smol";
          };
          bash.gitGuard = false;

          edit = {
            mode = "hashline";
            fuzzyMatch = true;
            fuzzyThreshold = 0.95;
            streamingAbort = true;
            recoverInlineEdits = true;
            blockAutoGenerated = true;
            enforceSeenLines = true;
            blackbox.enabled = false;
            autoRepair.enabled = true;
          };
          readLineNumbers = false;
          read = {
            defaultLimit = 200;
            renderMarkdown = false;
            toolResultPreview = false;
            summarize = {
              enabled = true;
              prose = false;
            };
          };
          lsp = {
            enabled = true;
            lazy = true;
            shared = true;
            formatOnWrite = true;
            diagnosticsOnWrite = true;
            diagnosticsOnEdit = true;
            diagnosticsDeduplicate = true;
            requestTimeout = 20;
          };
          astGrep.enabled = true;
          astEdit.enabled = true;
          debug.enabled = true;
          grep.enabled = true;

          bash = {
            enabled = true;
            allowCompoundCommands = true;
            autoBackground.enabled = true;
            direnv = "auto";
          };
          bashInterceptor.enabled = true;
          shellMinimizer = {
            enabled = true;
            sourceOutlineLevel = "default";
          };
          eval = {
            py = true;
            js = true;
            tools.enabled = true;
            workpool.freshAgents = false;
            autoBackground.enabled = false;
          };
          python = {
            kernelMode = "session";
            interpreter = "";
          };

          todo = {
            enabled = true;
            reminders = true;
            remindersMax = 3;
            eager = "default";
          };
          glob.enabled = true;
          launch.enabled = true;
          speechgen.enabled = false;
          generate_image.enabled = true;
          computer = {
            enabled = false;
            display = "all";
          };
          checkpoint.enabled = true;
          fetch.enabled = true;
          vault.enabled = false;
          github = {
            enabled = true;
            cache.enabled = true;
          };
          web_search.enabled = true;
          # Enables OMP's security_scan tool; this is not a sandbox.
          security.enabled = true;
          browser = {
            enabled = true;
            relay = false;
            headless = true;
            cmux = true;
            freezeOnTurnEnd = true;
            idleCloseSec = 600;
          };
          images.questionTimeoutMs = 300000;

          plan = {
            enabled = true;
            defaultOnStartup = false;
            autosave = false;
          };
          goal = {
            enabled = true;
            statusInFooter = true;
            continuationModes = [ "interactive" ];
          };
          title = {
            generator = "tiny";
            refreshOnReplan = false;
          };
          task = {
            autoParallel = "suggest";
            agentIdleTtlMs = 180000;
            maxIdleAgents = 4;
            eager = "default";
            batch = true;
            completionProbe = false;
            enableEffort = true;
            maxConcurrency = 8;
            enableLsp = true;
            maxRecursionDepth = 1;
            maxRuntimeMs = 0;
            softRequestBudget = 120;
            # Long implementation assignments keep their own larger request budget.
            agentSoftRequestBudget.task = 300;
            agentModelOverrides = {
              scout = "@scout";
              sonic = "@tiny";
              task = "@task";
              reviewer = "openai-codex/gpt-6.3-astra:high";
              security-reviewer = "openai-codex/gpt-6.3-astra:high";
            };
            softRequestBudgetNotice = true;
            maxEffort = "high";
            prewalk = false;
            isolation.enabled = true;
            isolation.apply = true;
            isolation.merge = "patch";
            isolation.commits = "generic";
          };
          isolation.backend = "auto";
          worktree.clone = true;
          worktree.onStart = "off";
          worktree.onExit = "ask";
          worktree.cleanSource = false;
          task.showResolvedModelBadge = true;
          skills = {
            enabled = true;
            enableSkillCommands = true;
            enableClaudeProject = true;
            enablePiUser = true;
            enablePiProject = true;
            # The large ~/.agents collection stays installed, but is opt-in for OMP.
            enableAgentsUser = false;
            enableAgentsProject = true;
            customDirectories = [
              "/home/zynix/.omp/agent/skills"
            ];
          };
          commands = {
            enableClaudeProject = true;
            enableOpencodeProject = true;
          };

          providers.maxInFlightRequests = {
            "openai-codex" = 4;
          };
          codexResets = {
            autoRedeem5h = "no";
            autoRedeemWeekly = "no";
          };
          claudeResets = {
            autoRedeem5h = "no";
            autoRedeemWeekly = "no";
          };
          exa.enabled = true;
          secrets.enabled = "on";
          dev = {
            autoqa = false;
            autoqaConsent = "denied";
          };

        };
        configFile = (pkgs.formats.yaml { }).generate "omp-config.yml" ompSettings;
      in
      {

        home.packages = [ pkgs.omp ];

        # Seed mutable user files once; later rebuilds preserve edits and credentials.
        # Superpowers maintains its own versioned extension path in a separate activation.
        home.activation.ompConfig = lib.mkForce {
          before = [ ];
          after = [ "writeBoundary" ];
          data = ''
            run mkdir -p "$HOME/.omp/agent"
            run mkdir -p "$HOME/.omp/agent/extensions/zen-free"
            run mkdir -p "$HOME/.omp/agent/skills"
            if [ ! -f "$HOME/.omp/agent/.env" ]; then
              run install -m 600 ${pkgs.writeText "omp-env" "OMP_MNEMOPI_EMBED_IDLE_MS=180000\n"} "$HOME/.omp/agent/.env"
            fi
            if [ -d "$HOME/.agents/skills/reverse-engineer-anything" ]; then
              run ln -sfn "$HOME/.agents/skills/reverse-engineer-anything" "$HOME/.omp/agent/skills/reverse-engineer-anything"
            fi
            if [ ! -f "$HOME/.omp/agent/config.yml" ]; then
              run install -m 600 ${configFile} "$HOME/.omp/agent/config.yml"
            fi
            if [ ! -f "$HOME/.omp/agent/models.yml" ]; then
              run install -m 600 ${./omp/models.yml} "$HOME/.omp/agent/models.yml"
            fi
            for name in index.ts transport.ts index.test.ts transport.test.ts; do
              if [ ! -e "$HOME/.omp/agent/extensions/zen-free/$name" ]; then
                run install -m 600 ${./omp/zen-free}/"$name" "$HOME/.omp/agent/extensions/zen-free/$name"
              fi
            done
            # The extension resolves its own imports through this link when run under
            # `bun test`; OMP's own loader resolves the host modules itself. Repoint it on
            # every rebuild so it never pins a garbage-collected store path.
            run ln -sfn ${pkgs.omp}/lib/omp/node_modules "$HOME/.omp/agent/extensions/zen-free/node_modules"
          '';
        };
      }
    )
  ];
}
