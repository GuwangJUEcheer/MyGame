package com.mxw.uifl.controls
{
   import com.mxw.common.gameCommon.managers.InstanceManager;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.DisplayObjectContainer;
   import flash.display.Sprite;
   import flash.text.TextField;
   import flash.text.TextFieldAutoSize;
   import flash.text.TextFormat;
   import flash.text.TextFormatAlign;
   import gs.TweenLite;
   
   public class MessageTipPane extends Sprite
   {
      
      public static var container:DisplayObjectContainer;
      
      public static const MAX_LINES:int = 10;
      
      private var AryTfs:Array = [];
      
      public var tf:TextField;
      
      public function MessageTipPane()
      {
         super();
         mouseChildren = mouseEnabled = false;
      }
      
      public static function getInstance() : MessageTipPane
      {
         return InstanceManager.createSingletonInstance(MessageTipPane);
      }
      
      private function createTextField(param1:String, param2:String = "#ffff00") : void
      {
         var _loc3_:TextFormat = new TextFormat();
         _loc3_.color = 16776960;
         _loc3_.align = TextFormatAlign.LEFT;
         _loc3_.size = 14;
         this.tf = new TextField();
         this.tf.filters = BaseUtil.getGlowFilter();
         this.tf.width = 300;
         this.tf.autoSize = TextFieldAutoSize.LEFT;
         this.tf.wordWrap = true;
         this.tf.multiline = true;
         this.tf.setTextFormat(_loc3_);
         this.tf.defaultTextFormat = _loc3_;
         this.tf.htmlText = "<font color=\"" + param2 + "\">" + param1 + "</font>";
         addChild(this.tf);
      }
      
      public function position() : void
      {
      }
      
      public function showMessage(param1:String, param2:String = "#ffff00") : void
      {
         var _loc3_:MessageTipPane = null;
         var _loc4_:MessageTipPane = null;
         var _loc5_:int = 0;
         var _loc6_:MessageTipPane = null;
         var _loc7_:Number = NaN;
         param2 = "#ffff00";
         if(param1 != null && param1 != "")
         {
            _loc3_ = new MessageTipPane();
            _loc3_.createTextField(param1,param2);
            TweenLite.to(_loc3_.tf,5,{
               "y":-60,
               "alpha":0,
               "onComplete":this.onFinishTween,
               "onCompleteParams":[_loc3_]
            });
            this.AryTfs.push(_loc3_);
            if(container)
            {
               container.addChild(_loc3_);
            }
            while(this.AryTfs.length > MAX_LINES)
            {
               _loc4_ = this.AryTfs.shift();
               if(Boolean(container) && Boolean(_loc4_))
               {
                  container.removeChild(_loc4_);
                  _loc4_ = null;
               }
               _loc5_ = 0;
               while(_loc5_ < this.AryTfs.length)
               {
                  _loc6_ = this.AryTfs[_loc5_] as MessageTipPane;
                  _loc7_ = 1 * (_loc5_ + 1) / MAX_LINES;
                  _loc6_.tf.alpha = _loc7_;
                  _loc6_.tf.y = -60 * (1 - _loc7_);
                  TweenLite.to(_loc6_.tf,5 * _loc7_,{
                     "y":-60,
                     "alpha":0,
                     "onComplete":this.onFinishTween,
                     "onCompleteParams":[_loc6_]
                  });
                  _loc5_++;
               }
            }
         }
      }
      
      private function onFinishTween(param1:MessageTipPane) : void
      {
         var _loc2_:int = 0;
         if(container)
         {
            _loc2_ = 0;
            while(_loc2_ < this.AryTfs.length)
            {
               if(this.AryTfs[_loc2_] == param1)
               {
                  this.AryTfs.splice(_loc2_,1);
                  break;
               }
               _loc2_++;
            }
            if(Boolean(container) && container.contains(param1))
            {
               container.removeChild(param1);
            }
         }
      }
   }
}

