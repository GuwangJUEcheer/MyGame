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

      private var _tenseiganBanner:MovieClip;

      private var _blessing:int;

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
         this._descField.setSize(300,58);
         this._descField.setPosition(15,304);
         addChild(this._descField);
         this._openButton = this.createButton("激活白眼",-1,312);
         this._feedButton = this.createButton("注入精魄",ByakuganProcessor.FEED,334);
         this._openButton.addEventListener(MouseEvent.CLICK,this.onMainButton);
         this.showStatus(ByakuganManager.getInstance().stage,ByakuganManager.getInstance().count,ByakuganManager.getInstance().blessing);
      }

      private function onMainButton(param1:MouseEvent) : void
      {
         ByakuganProcessor.getInstance().request(this._stage < 1 ? ByakuganProcessor.OPEN : ByakuganProcessor.BREAKTHROUGH);
      }

      public function refresh() : void
      {
         ByakuganProcessor.getInstance().request(ByakuganProcessor.STATUS);
         this.showStatus(ByakuganManager.getInstance().stage,ByakuganManager.getInstance().count,ByakuganManager.getInstance().blessing);
      }

      public function showStatus(param1:int, param2:int, param3:int) : void
      {
         this._stage = param1;
         this._count = param2;
         this._blessing = param3;
         var _loc4_:int = this.requirement();
         this.showBanner();
         this._progressBar.setData(param2,_loc4_);
         this.updateAttributes(_loc4_);
         this._stateLabel.htmlText = this.stateText(_loc4_);
         this._descField.htmlText = this.descriptionText();
         this._openButton.text = param1 < 1 ? "激活白眼" : (param1 == 1 ? "突破转生眼" : "转生眼");
         this._openButton.enabled = param1 < 1 || param1 == 1 && param2 >= _loc4_;
         this._feedButton.text = param1 >= 2 ? "注入六道精华" : "注入精魄";
         this._feedButton.enabled = param1 >= 1 && param2 < _loc4_;
      }

      private function showBanner() : void
      {
         if(this._stage >= 2 && this._tenseiganBanner == null)
         {
            this._tenseiganBanner = new UISwfMovieClipAgent("UISwf_BaiYan2_Image",true).mcIgnoreLoading;
            this._tenseiganBanner.x = this._tenseiganBanner.y = 3;
            this._tenseiganBanner.mouseChildren = this._tenseiganBanner.mouseEnabled = false;
            addChildAt(this._tenseiganBanner,getChildIndex(this._banner) + 1);
         }
         this._banner.visible = this._stage < 2;
         if(this._tenseiganBanner != null)
         {
            this._tenseiganBanner.visible = this._stage >= 2;
         }
      }

      private function stageConfig(param1:String) : Object
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"Byakugan");
         return ObjectAccessor.getFromObject(_loc2_,[this._stage >= 2 ? "stage2" : "stage1",param1]);
      }

      private function firstStageConfig(param1:String) : Object
      {
         var _loc2_:Object = ImgUtil.getImg(ImgType.Etc,"Byakugan");
         return ObjectAccessor.getFromObject(_loc2_,["stage1",param1]);
      }

      private function breakthroughConfig() : Object
      {
         var _loc1_:Object = ImgUtil.getImg(ImgType.Etc,"Byakugan");
         return ObjectAccessor.getFromObject(_loc1_,["stage2","stageUp"]);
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
            return "状态：<font color='#ff6666'>未激活</font>";
         }
         var _loc2_:String = this._stage >= 2 ? "转生眼　" : "";
         if(this._count >= param1)
         {
            if(this._stage < 2)
            {
               return "状态：<font color='#66ff66'>圆满</font>　祝福值：" + this._blessing + "/" + int(this.breakthroughConfig()["zhufu_show"]);
            }
            return _loc2_ + "状态：<font color='#66ff66'>圆满</font>";
         }
         return _loc2_ + "状态：修炼中（" + this._count + "/" + param1 + "）";
      }

      private function descriptionText() : String
      {
         var _loc1_:Object = this.firstStageConfig("stageUp");
         var _loc2_:Object = this.stageConfig("levelUp");
         var _loc3_:Object = this.breakthroughConfig();
         var _loc4_:String = "";
         if(this._stage < 2 && _loc1_)
         {
            _loc4_ += "激活：" + StringTool.getItemString(int(_loc1_["needItemId"])) + "×" + _loc1_["needItemCnt"] + "<br/>";
         }
         if(_loc2_)
         {
            _loc4_ += "修炼：" + StringTool.getItemString(int(_loc2_["itemId"])) + "×" + _loc2_["maxItemCnt"] + "<br/>";
         }
         if(this._stage < 2 && _loc3_)
         {
            _loc4_ += "突破转生眼：" + StringTool.getItemString(int(_loc3_["needItemId"])) + "×" + _loc3_["needItemCnt"] + "/次，祝福值" + _loc3_["zhufu_min"] + "-" + _loc3_["zhufu_max"] + "<br/>";
         }
         return _loc4_ + "白眼圆满后：柔拳加成×5，八卦空掌伤害×2";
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
         var _loc2_:MBar = null;
         var _loc1_:int = 0;
         while(_loc1_ < ATTRIBUTE_TYPES.length)
         {
            _loc2_ = this.createBar(ATTRIBUTE_NAMES[_loc1_],_loc1_ < LEFT_COLUMN_ROWS ? 40 : 90);
            if(_loc1_ < LEFT_COLUMN_ROWS)
            {
               _loc2_.x = 15;
               _loc2_.y = 206 + 20 * _loc1_;
            }
            else
            {
               _loc2_.x = MBar(this._attributeBars[0]).x + MBar(this._attributeBars[0]).width + 25;
               _loc2_.y = 206 + 20 * (_loc1_ - LEFT_COLUMN_ROWS);
            }
            this._attributeBars.push(_loc2_);
            _loc1_++;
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
         var action:int = param2;
         var _loc4_:MButton3 = new MButtonF();
         _loc4_.width = UIConfig.btn_width_six;
         _loc4_.x = 321;
         _loc4_.y = param3;
         _loc4_.text = param1;
         addChild(_loc4_);
         if(action >= 0)
         {
            _loc4_.addEventListener(MouseEvent.CLICK,function(event:MouseEvent):void
            {
               ByakuganProcessor.getInstance().request(action);
            });
         }
         return _loc4_;
      }
   }
}
