package com.mxw.uifl.controls.yiZhi
{
   import com.mxw.common.gameCommon.display.ByteArrayImage;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.uifl.base.controls.MToolTip;
   import com.mxw.uifl.base.controls.RotateComponent;
   import flash.display.DisplayObjectContainer;
   import flash.text.TextField;
   import flash.text.TextFormat;
   
   public class YiZhiTip extends MToolTip
   {
      
      private static const MAX_WIDTH:int = 246;
      
      private var _icon:RotateComponent;
      
      private var _type:int;
      
      public function YiZhiTip()
      {
         super();
         this.createChildren();
      }
      
      public static function createToolTip2(param1:DisplayObjectContainer = null, param2:* = null, param3:Object = null) : YiZhiTip
      {
         var _loc4_:YiZhiTip = new YiZhiTip();
         _loc4_._type = 2;
         _loc4_.showToolTip(param1,param2,param3);
         return _loc4_;
      }
      
      public static function createToolTip(param1:DisplayObjectContainer = null, param2:* = null, param3:Object = null) : YiZhiTip
      {
         var _loc4_:YiZhiTip = new YiZhiTip();
         _loc4_._type = 1;
         _loc4_.showToolTip(param1,param2,param3);
         return _loc4_;
      }
      
      public function drawNow() : void
      {
         this.setValue();
      }
      
      override public function removeTip() : void
      {
         if(this._icon)
         {
            this._icon.stop();
         }
         super.removeTip();
      }
      
      private function createChildren() : void
      {
         back = new ToolTip_background();
         back.width = MAX_WIDTH;
         addChild(back);
         tf = new TextField();
         tf.wordWrap = tf.multiline = true;
         tf.width = MAX_WIDTH - 70;
         var _loc1_:TextFormat = new TextFormat();
         _loc1_.color = 16777215;
         _loc1_.leading = 5;
         _loc1_.font = CN.COMMON_FONT;
         _loc1_.size = 12;
         tf.setTextFormat(_loc1_);
         tf.x = 7;
         tf.y = 7;
         addChild(tf);
      }
      
      override protected function setValue() : void
      {
         var _loc1_:YiZhiData = YiZhiData(_value);
         var _loc2_:String = "";
         if(this._type == 1)
         {
            _loc2_ = "<font color=\'#" + _loc1_.textColor.toString(16) + "\'>" + _loc1_.name + " Lv." + _loc1_.level + "</font><br>" + "<font color=\'#ffffff\'>" + _loc1_.desc;
            if(_loc1_.detailDesc)
            {
               _loc2_ += "<br>" + _loc1_.detailDesc;
            }
            _loc2_ += "</font><br><font color=\'#fff000\'>" + LangUtil.get("PERSONAL_SHOP_PRICE") + _loc1_.price + "</font>";
         }
         else if(this._type == 2)
         {
            _loc2_ = "<font color=\'#" + _loc1_.textColor.toString(16) + "\'>" + _loc1_.name + " Lv." + _loc1_.level + "</font><br>" + "<font color=\'#ffffff\'>" + LangUtil.get("YIZHI_YI_ZHI_EXP") + " " + _loc1_.exp + "/" + _loc1_.maxExp + "</font><br>" + "<font color=\'#ff0000\'>" + _loc1_.desc + "</font>";
            if(_loc1_.detailDesc)
            {
               _loc2_ += "<br><font color=\'#ffffff\'>" + _loc1_.detailDesc + "</font>";
            }
         }
         tf.htmlText = _loc2_;
         tf.height = tf.textHeight + 6;
         back.height = tf.height + 10;
         if(this._icon)
         {
            this._icon.stop();
            if(this._icon.parent)
            {
               removeChild(this._icon);
            }
         }
         var _loc3_:ByteArrayImage = new ByteArrayImage();
         _loc3_.data = YiZhiData(_value).iconInfo;
         this._icon = new RotateComponent(_loc3_);
         RotateComponent(this._icon).speed = YiZhiData(_value).speed;
         this._icon.x = YiZhiTip.MAX_WIDTH - 65;
         this._icon.y = 7;
         addChild(this._icon);
      }
   }
}

