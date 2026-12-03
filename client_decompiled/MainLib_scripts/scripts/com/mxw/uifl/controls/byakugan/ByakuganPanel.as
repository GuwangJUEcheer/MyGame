package com.mxw.uifl.controls.byakugan
{
   import com.mxw.common.ImgUtil;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.utils.ObjectAccessor;
   import com.mxw.common.tools.ImgType;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.net.client.handlers.channel.ByakuganProcessor;
   import com.mxw.uifl.base.controls.MBar;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.MovieClip;
   import flash.events.MouseEvent;
   import flash.text.TextFormat;
   
   public class ByakuganPanel extends MUIComponent
   {
      
      private static const ATTRIBUTE_TYPES:Array = ["maxhp","atk","def","avd","damage_reduce","damage_reflect","bsk","atkspeed"];
      
      private static const ATTRIBUTE_NAMES:Array = ["生命","攻击","防御","闪避","减伤","反弹","暴击","攻速"];
      
      private static const LEFT_COLUMN_ROWS:int = 4;
      
      private var _banner:MovieClip;
      
      private var _stateLabel:MLabel;
      
      private var _progressBar:MBar;
      
      private var _attributeBars:Array = [];
      
      private var _descField:TextArea2;
      
      private var _openButton:MButton3;
      
      private var _feedButton:MButton3;
      
      private var _stage:int;
      
      private var _count:int;
      
      public function ByakuganPanel()
      {
         super();
      }
      
      override protected function createChildren() : void
      {
         setSize(421,367);
         setSkin(MPane_background);
         this._banner = new UISwfMovieClipAgent("UISwf_BaiYan1_Image",true).mcIgnoreLoading;
         this._banner.x = this._banner.y = 3;
         this._banner.mouseChildren = this._banner.mouseEnabled = false;
         addChild(this._banner);
         this._stateLabel = BaseUtil.getLabel("");
         this._stateLabel.width = 414;
         this._stateLabel.adjustContent = false;
         this._stateLabel.setPosition(8,158);
         addChild(this._stateLabel);
         this._progressBar = this.createBar("修炼进度",60);
         this._progressBar.x = 15;
         this._progressBar.y = 180;
         this.createAttributeBars();
         this._descField = new TextArea2();
         this._descField.paddingH = this._descField.paddingV = 0;
         this._descField.hasGlow = true;
         this._descField.setSize(300,44);
         this._descField.setPosition(15,304);
         addChild(this._descField);
         this._openButton = this.createButton("激活白眼",ByakuganProcessor.OPEN,312);
         this._feedButton = this.createButton("注入精魄",ByakuganProcessor.FEED,334);
         this.showStatus(ByakuganManager.getInstance().stage,ByakuganManager.getInstance().count);
      }
      
      public function refresh() : void
      {
         ByakuganProcessor.getInstance().request(ByakuganProcessor.STATUS);
         this.showStatus(ByakuganManager.getInstance().stage,ByakuganManager.getInstance().count);
      }
      
      public function showStatus(param1:int, param2:int) : void
      {
         this._stage = param1;
         this._count = param2;
         var _loc3_:int = this.requirement();
         this._progressBar.setData(param2,_loc3_);
         this.updateAttributes(_loc3_);
         this._stateLabel.htmlText = this.stateText(_loc3_);
         this._descField.htmlText = this.descriptionText();
         this._openButton.enabled = param1 < 1;
         this._feedButton.enabled = param1 >= 1 && param2 < _loc3_;
      }
      
      private function stageConfig(param1:String) : Object
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"Byakugan");
         return ObjectAccessor.getFromObject(_loc2_,["stage1",param1]);
      }
      
      private function requirement() : int
      {
         var _loc1_:Object = this.stageConfig("levelUp");
         return _loc1_ ? int(_loc1_["maxItemCnt"]) : 1;
      }
      
      private function stateText(param1:int) : String
      {
         if(this._stage < 1)
         {
            return "状态：<font color=\'#ff6666\'>未激活</font>";
         }
         if(this._count >= param1)
         {
            return "状态：<font color=\'#66ff66\'>圆满</font>";
         }
         return "状态：修炼中（" + this._count + "/" + param1 + "）";
      }
      
      private function descriptionText() : String
      {
         var _loc1_:Object = this.stageConfig("stageUp");
         var _loc2_:Object = this.stageConfig("levelUp");
         var _loc3_:String = "";
         if(_loc1_)
         {
            _loc3_ += "激活：" + StringTool.getItemString(int(_loc1_["needItemId"])) + "×" + _loc1_["needItemCnt"] + "<br/>";
         }
         if(_loc2_)
         {
            _loc3_ += "修炼：" + StringTool.getItemString(int(_loc2_["itemId"])) + "×" + _loc2_["maxItemCnt"] + "<br/>";
         }
         return _loc3_ + "圆满后：柔拳加成×5，八卦空掌伤害×2";
      }
      
      private function updateAttributes(param1:int) : void
      {
         var _loc2_:Object = this.stageConfig("attrs");
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         for each(_loc3_ in _loc2_)
         {
            _loc4_ = ATTRIBUTE_TYPES.indexOf(_loc3_["type"]);
            if(_loc4_ >= 0)
            {
               _loc5_ = int(_loc3_["value"]);
               _loc6_ = this._stage >= 1 && param1 > 0 ? int(_loc5_ * this._count / param1) : 0;
               MBar(this._attributeBars[_loc4_]).setData(_loc6_,_loc5_);
            }
         }
      }
      
      private function createAttributeBars() : void
      {
         var _loc1_:MBar = null;
         var _loc2_:int = 0;
         while(_loc2_ < ATTRIBUTE_TYPES.length)
         {
            _loc1_ = this.createBar(ATTRIBUTE_NAMES[_loc2_],_loc2_ < LEFT_COLUMN_ROWS ? 40 : 90);
            if(_loc2_ < LEFT_COLUMN_ROWS)
            {
               _loc1_.x = 15;
               _loc1_.y = 206 + 20 * _loc2_;
            }
            else
            {
               _loc1_.x = MBar(this._attributeBars[0]).x + MBar(this._attributeBars[0]).width + 25;
               _loc1_.y = 206 + 20 * (_loc2_ - LEFT_COLUMN_ROWS);
            }
            this._attributeBars.push(_loc1_);
            _loc2_++;
         }
      }
      
      private function createBar(param1:String, param2:Number) : MBar
      {
         var _loc3_:MBar = new MBarExpF();
         _loc3_.labelText = param1;
         addChild(_loc3_);
         var _loc4_:TextFormat = new TextFormat();
         _loc4_.color = UIConfig.UI_ORANGE;
         _loc4_.bold = false;
         _loc4_.font = LangUtil.get("COMMON_FONT");
         _loc3_.labelFormat = _loc4_;
         _loc3_.setLabelWidth(param2);
         return _loc3_;
      }
      
      private function createButton(param1:String, param2:int, param3:Number) : MButton3
      {
         var action:int = 0;
         action = param2;
         var _loc4_:MButton3 = new MButtonF();
         _loc4_.width = UIConfig.btn_width_six;
         _loc4_.x = 321;
         _loc4_.y = param3;
         _loc4_.text = param1;
         addChild(_loc4_);
         _loc4_.addEventListener(MouseEvent.CLICK,function(param1:MouseEvent):void
         {
            ByakuganProcessor.getInstance().request(action);
         });
         return _loc4_;
      }
   }
}

