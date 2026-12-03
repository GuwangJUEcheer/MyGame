package com.mxw.uifl.controls
{
   import com.mxw.common.API;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.uifl.base.controls.MWindow;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.events.MapNamePaneEvent;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import gs.TweenLite;
   
   public class MapNamePane extends MWindow
   {
      
      private var tf:TextField;
      
      private var _mapName:String = "";
      
      public function MapNamePane()
      {
         super();
         this.init();
      }
      
      private function init() : void
      {
         windowName = UIConfig.MAP_NAME_PANE;
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.size = 30;
         _loc1_.bold = true;
         _loc1_.color = 65280;
         this.tf = new TextField();
         this.tf.setTextFormat(_loc1_);
         this.tf.defaultTextFormat = _loc1_;
         this.tf.autoSize = TextFieldAutoSize.LEFT;
         this.tf.filters = BaseUtil.getGlowFilter();
         this.tf.alpha = 0;
         addChild(this.tf);
         mouseChildren = mouseEnabled = false;
      }
      
      private function continueShowTF() : void
      {
         TweenLite.to(this.tf,3,{
            "alpha":1,
            "onComplete":this.hideTF
         });
      }
      
      private function hideTF() : void
      {
         TweenLite.to(this.tf,1,{
            "alpha":0,
            "onComplete":this.dispatchRemoveEvent
         });
      }
      
      public function setData() : void
      {
         var _loc1_:String = StringTool.getMapString(API.map.data.idGetData);
         if(_loc1_ != this._mapName)
         {
            this.tf.text = "【" + _loc1_ + "】";
            this._mapName = _loc1_;
            TweenLite.to(this.tf,2,{
               "alpha":0,
               "onComplete":this.showTF
            });
         }
      }
      
      private function dispatchRemoveEvent() : void
      {
         var _loc1_:MapNamePaneEvent = new MapNamePaneEvent(MapNamePaneEvent.REMOVE_PANE);
         dispatchEvent(_loc1_);
      }
      
      private function showTF() : void
      {
         TweenLite.to(this.tf,1,{
            "alpha":1,
            "onComplete":this.continueShowTF
         });
      }
   }
}

