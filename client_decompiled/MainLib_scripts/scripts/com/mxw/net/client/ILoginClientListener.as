package com.mxw.net.client
{
   import com.mxw.data.CharacterEntry;
   import com.mxw.data.CharacterEntryList;
   import com.mxw.data.ServerList;
   
   public interface ILoginClientListener extends IBaseClientListener
   {
      
      function onServerList(param1:ServerList) : void;
      
      function onServerListEnd() : void;
      
      function onLoginOK() : void;
      
      function onDeleteChar(param1:Boolean) : void;
      
      function onCharacterList(param1:CharacterEntryList, param2:int) : void;
      
      function onServerIp(param1:String, param2:int, param3:int, param4:int, param5:int) : void;
      
      function onLoginFailed(param1:int) : void;
      
      function onSelectChar(param1:int) : void;
      
      function onActivateQueryResult(param1:Boolean, param2:String) : void;
      
      function onGenderChanged(param1:String, param2:int) : void;
      
      function onAddNewCharacterEntry(param1:CharacterEntry) : void;
      
      function onChooseGender(param1:String) : void;
      
      function onGeneratedCharName(param1:String) : void;
      
      function onServerStatus(param1:int) : void;
   }
}

