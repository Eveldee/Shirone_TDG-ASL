state("Shirone the Dragon Girl") { }

startup
{
    // Load asl-help binary and instantiate it
    // Will inject code into the asl in the background
    Assembly.Load(File.ReadAllBytes("Components/asl-help")).CreateInstance("Unity");

    // Set the helper to load the scene manager, you probably want this
    // (the helper is set at vars.Helper automagically)
    vars.Helper.LoadSceneManager = true;
}

init
{
    // This is where we will load custom properties from the code, empty for now
    vars.Helper.TryLoad = (Func<dynamic, bool>)(mono =>
    {

        vars.Helper["stageName"] = mono.MakeString(
            "GameState",
            1,
            "instance",
            "stageName"
        );

        vars.Helper["checkpointName"] = mono.MakeString(
            "GameState",
            1,
            "instance",
            "checkpointName"
        );

        vars.Helper["currentChapter"] = mono.Make<int>(
            "GameState",
            1,
            "instance",
            "currentChapter"
        );

        vars.Helper["isCutscenePlaying"] = mono.Make<bool>(
            "TimelineManager",
            1,
            "instance",
            "isPlaying"
        );

        vars.Helper["isTitleScreen"] = mono.Make<bool>(
            "GameManager",
            1,
            "instance",
            "isTitle"
        );

        vars.Helper["isLoadingScreen"] = mono.Make<bool>(
            "ScreenLoadScene",
            1,
            "instance",
            "screen",
            0x10,
            0x57
        );

        return true;
    });

    // Savepoints map
    vars.savepointsMap = new Dictionary<string, int>
    {
        { "Savepoint 1-1", 101 },
        { "Savepoint 1-2", 102 },
    };

    // Logic variables
    vars.savepointIndex = 0;
    vars.startScene  = false;
}

update
{
    if (current.checkpointName != old.checkpointName)
    {
        vars.Log("GameState.checkpointName: '" + current.checkpointName + "'");
    }

    if (current.isTitleScreen != old.isTitleScreen)
    {
        vars.Log("GameManager.isTitleScreen: '" + current.isTitleScreen + "'");
    }

    if (current.isLoadingScreen != old.isLoadingScreen)
    {
        vars.Log("GameManager.isLoadingScreen: '" + current.isLoadingScreen + "'");
    }
}

split
{
    if (current.checkpointName != old.checkpointName)
    {
        int targetIndex;
        if (vars.savepointsMap.TryGetValue(current.checkpointName, out targetIndex))
        {
            // Only split if player is progressing (does not count going backwards)
            // This logic also allow "skips" by skipping savepoints
            if (vars.savepointIndex < targetIndex)
            {
                vars.savepointIndex = targetIndex;

                return true;
            }
        }
    }
}

start
{
    // Find new game start
    if (current.checkpointName != old.checkpointName)
    {
        if (current.checkpointName == "Savepoint Start-1")
        {
            vars.startScene = true;
        }
    }

    // Wait for first cutscene to end (goes from isCutscenePlaying True -> False)
    if (vars.startScene && (old.isCutscenePlaying && !current.isCutscenePlaying))
    {
        return true;
    }
}

isLoading
{
    return current.isLoadingScreen;
}

reset
{
    if (current.isTitleScreen && !old.isTitleScreen)
    {
        return true;
    }
}

onStart
{
    vars.savepointIndex = 0;
    vars.startScene = false;
}

onReset
{
    vars.savepointIndex = 0;
    vars.startScene = false;
}