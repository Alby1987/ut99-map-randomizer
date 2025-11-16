//**************************************************************
//  MapRandomizer.MapRandomizer                                *
//-------------------------------------------------------------*
//                                                             *
//  Mutator that hijacks a game's map list type so that the    *
//  map selection implemented by MapList::GetNextMap() can     *
//  be overridden and therefore support random map cycling     *
//  or selection.                                              *
//                                                             *
//  Note that this is the release version; all support for     *
//  DebugLog() and DebugEvent() has been removed.              *
//                                                             *
//-------------------------------------------------------------*
//  (c) gweb@zen.co.uk 2000                                    *
//  Patched by Alby87 to add the map skip                      *
//**************************************************************

class MapRandomizer expands Mutator config(MapRandomizer); 

var config  bool                        RandomMaps;
var         class<MapRandomizerMapList> RML_Class;

function bool HandleEndGame()
{
    local bool l_bResult;

    //  Hijack the game's map list type
    HijackMapList();
    
    //  Forward the handler to the next mutator
    if ( NextMutator != None )
        l_bResult = NextMutator.HandleEndGame();
    else
        l_bResult = false;
        
    return l_bResult;
}

function bool HijackMapList()
{
    local MapRandomizerMapList  l_mlRandom;
    local bool                  l_bResult;

    //  Assume failure
    l_bResult = false;

    //  Get the gameinfo. If this is None, we're running on
    //  a client, not a server.
    if( DeathMatchPlus(Level.Game) != None )
    {
        if( DeathMatchPlus(Level.Game).MapListType != None )
        {
            if( DeathMatchPlus(Level.Game).MapListType != RML_Class )
            {
                //  Spawn a random map list
                l_mlRandom = spawn( RML_Class );
                if( l_mlRandom != None )
                {
                    //  Set the random map list's debug option to the mutator's debug option
                    //  Commented out for release version.
                    //  l_mlRandom.DebugLogs = DebugLogs;

                    //  Initialized the list according to the user's requirements
                    if( l_mlRandom.Initialise( RandomMaps, DeathMatchPlus(Level.Game) ) )
                    {
                        //  Hijack the game's map list type and indicate success
                        DeathMatchPlus(Level.Game).MapListType = RML_Class;
                        l_bResult = true;
                    }

                    //  Clean up
                    l_mlRandom.Destroy();
                }
            }
            else
            {
                //  If the game's map list type has already been hijacked, this can
                //  be regarded as success. Note that this should never occur; the 
                //  initial design of the Map Randomizer means that HijackMapList is
                //  called each time the game ends, to get the next map. So, when the
                //  game starts in the next map, it's back to the original game type.
                //  This means that subclassed map lists should work just fine, unless
                //  they subclass GetNextMap(). See MapRandomizer.txt for some notes
                //  on this behaviour.
                l_bResult = true;
            }
        }
    }

    return l_bResult;
}

function Mutate(string string, PlayerPawn sender)
{
	//  Check if someone requested a map skip
	if (string=="skipmap") {
		//  Get the gameinfo. If this is None, we're running on
    	//  a client, not a server.
		if( DeathMatchPlus(Level.Game) != None )
    	{
    		//  Check if requester is an admin
    	    if (sender.bAdmin)
    	    {
    			Log(sender.PlayerReplicationInfo.PlayerName@"requested a map skip");
    			BroadcastMessage( sender.PlayerReplicationInfo.PlayerName@"requested a map skip." );
				DeathMatchPlus(Level.Game).EndGame("skipmap");
			}
			else
			{
				sender.ClientMessage("You are not a server administrator");
			}
		}
	}
	Super.Mutate(string,sender);
}

defaultproperties
{
	RML_Class=Class'MapRandomizerMapList'
}
