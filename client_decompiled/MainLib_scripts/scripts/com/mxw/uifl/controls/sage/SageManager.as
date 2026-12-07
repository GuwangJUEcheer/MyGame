package com.mxw.uifl.controls.sage
{
   import com.mxw.common.gameCommon.managers.InstanceManager;
   
   public class SageManager
   {
      
      public var status:Object;
      
      private var _panel:SagePanel;
      
      public function SageManager()
      {
         super();
      }
      
      public static function getInstance() : SageManager
      {
         return InstanceManager.createSingletonInstance(SageManager);
      }
      
      public function get panel() : SagePanel
      {
         if(this._panel == null)
         {
            this._panel = new SagePanel();
         }
         return this._panel;
      }
      
      public function onStatus(param1:Object) : void
      {
         this.status = param1;
         if(this._panel != null)
         {
            this._panel.showStatus(param1);
         }
      }
   }
}

