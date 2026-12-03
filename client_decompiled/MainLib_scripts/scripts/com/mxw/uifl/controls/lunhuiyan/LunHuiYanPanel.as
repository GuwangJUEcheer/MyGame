package com.mxw.uifl.controls.lunhuiyan
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.StringTool;
   import com.mxw.common.ui.Style;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.skill.SkillInfo;
   import com.mxw.roles.mobAttack.SkillDataTool;
   import com.mxw.uifl.base.controls.MBar;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.MTextInput2;
   import com.mxw.uifl.base.controls.MUIComponent;
   import com.mxw.uifl.base.controls.ProgramButton;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.utils.BaseUtil;
   import com.mxw.uifl.controls.familly.ProgressView;
   import com.mxw.uifl.controls.skill.SkillCell;
   import com.mxw.uifl.utils.StyleUtil;
   import com.mxw.uifl.utils.TraceUtil;
   import flash.display.DisplayObject;
   import flash.display.Shape;
   import flash.display.Sprite;
   import flash.events.Event;
   import flash.events.MouseEvent;
   import flash.system.ApplicationDomain;
   import flash.text.TextFormat;
   import gs.TweenLite;
   
   public class LunHuiYanPanel extends MUIComponent
   {
      
      private var buttons:Array = [];
      
      private var _downPanel:Sprite;
      
      private var otherSkills:Array;
      
      private var _shanBiLabel:MLabel;
      
      private var _maskView:Shape;
      
      private var renShuNames:Array;
      
      private var _fangYuLabel:MLabel;
      
      private var _skillArray:Array = [];
      
      private var currJinHunCount:int;
      
      private var shuXingNames:Array;
      
      private var skillPanel:Sprite;
      
      private var _shiJieRenShuLabel:MLabel;
      
      private var currIndex:int;
      
      public var tiShengLunHuiYanWin:LunHuiYanTiShengWindow;
      
      private var _zhiYeRenShuLabel:MLabel;
      
      private var jieDuanName:Array = [];
      
      private var _jinDuBar:MBar;
      
      private var _gongJiLabel:MLabel;
      
      private var _isMyLunHuiYan:Boolean;
      
      private var _shengMingLabel:MLabel;
      
      private var lunHuiName:MTextInput2;
      
      private var _baoJiLabel:MLabel;
      
      private var _tiShengBtn:MButton3;
      
      private var _descField:TextArea2;
      
      private var currIndexCopy:int;
      
      private var _upPanel:Sprite;
      
      private var toolTipBtn:MToolTipText;
      
      private var _currShuXingLabel:MLabel;
      
      private var skin:Sprite;
      
      private var _currRenShuLabel:MLabel;
      
      public function LunHuiYanPanel(param1:Boolean)
      {
         super();
         this._isMyLunHuiYan = param1;
      }
      
      private function createJiachengStr(param1:LunHuiYanPropInfo) : String
      {
         var _loc2_:String = "";
         return _loc2_ + ("<br/>" + this.shuXingNames[0] + " +" + param1.gongJi + "<br/>" + this.shuXingNames[1] + " +" + param1.fangYu + "<br/>" + this.shuXingNames[2] + " +" + param1.shanBi + "<br/>" + this.shuXingNames[3] + " +" + param1.baoJi + "<br/>" + this.shuXingNames[4] + " +" + param1.shengMingZhi + "<br/>" + this.renShuNames[0] + " +" + param1.zhiYeRenShu + "<br/>" + this.renShuNames[1] + " +" + param1.shiJieRenShu);
      }
      
      public function hideView() : void
      {
         this.currIndexCopy = this.currIndex;
         if(Boolean(this.tiShengLunHuiYanWin) && Boolean(this.tiShengLunHuiYanWin.parent))
         {
            this.tiShengLunHuiYanWin.destroy();
            removeChild(this.tiShengLunHuiYanWin);
         }
         this.tiShengLunHuiYanWin = null;
         if(Boolean(this._maskView) && Boolean(this._maskView.parent))
         {
            removeChild(this._maskView);
         }
         this._maskView = null;
      }
      
      private function createSkillInfo(param1:int) : Object
      {
         var _loc2_:SkillInfo = new SkillInfo();
         _loc2_.id = param1;
         var _loc3_:Object = API.dataCenter.getSkillObject(_loc2_.id);
         _loc3_["coolTime"] = SkillDataTool.getSkillCooltime(_loc2_.id,1);
         _loc3_["isShouLiJianSkill"] = false;
         _loc3_["jieDuanMing"] = "";
         return _loc3_;
      }
      
      private function sixPathsValueText(param1:int, param2:String) : String
      {
         var _loc3_:LunHuiYanPropInfo = LunHuiYanManager.getInstance().allData["stage" + param1];
         var _loc4_:Number = Number(_loc3_[param2]);
         if(param1 != 9 || this.currIndex != 9)
         {
            return _loc4_;
         }
         var _loc5_:Number = Number(LunHuiYanManager.getInstance().allData["stage8"][param2]) * 2;
         var _loc6_:Number = _loc3_.maxJingHun;
         if(_loc6_ <= 0 || this.currJinHunCount >= _loc6_)
         {
            return _loc4_;
         }
         var _loc7_:Number = _loc5_ + Math.floor((_loc4_ - _loc5_) * this.currJinHunCount / _loc6_);
         return _loc7_ + "/" + _loc4_;
      }
      
      private function updateInfo(param1:int, param2:int = 0) : void
      {
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc3_:LunHuiYanPropInfo = LunHuiYanManager.getInstance().allData["stage" + param1];
         if(this._jinDuBar)
         {
            if(param1 < this.currIndex)
            {
               this._jinDuBar.setData(_loc3_.maxJingHun,_loc3_.maxJingHun);
            }
            else if(param1 == this.currIndex)
            {
               this._jinDuBar.setData(this.currJinHunCount,_loc3_.maxJingHun);
            }
            else
            {
               _loc5_ = 1;
               while(_loc5_ < this.currIndex)
               {
                  _loc4_ += LunHuiYanManager.getInstance().allData["stage" + _loc5_].maxJingHun;
                  _loc5_++;
               }
               _loc7_ = 1;
               while(_loc7_ <= param1)
               {
                  _loc6_ += LunHuiYanManager.getInstance().allData["stage" + _loc7_].maxJingHun;
                  _loc7_++;
               }
               this._jinDuBar.setData(_loc4_ + this.currJinHunCount,_loc6_);
            }
         }
         this.lunHuiName.text = this.jieDuanName[param1 - 1];
         this._currShuXingLabel.htmlText = CN.replaceString(LangUtil.get("LUNHUIYAN_SHUXING_DESC"),this.jieDuanName[param1 - 1]);
         this._gongJiLabel.htmlText = this.shuXingNames[0] + this.sixPathsValueText(param1,"gongJi");
         this._fangYuLabel.htmlText = this.shuXingNames[1] + this.sixPathsValueText(param1,"fangYu");
         this._shanBiLabel.htmlText = this.shuXingNames[2] + this.sixPathsValueText(param1,"shanBi");
         this._baoJiLabel.htmlText = this.shuXingNames[3] + this.sixPathsValueText(param1,"baoJi");
         this._shengMingLabel.htmlText = this.shuXingNames[4] + this.sixPathsValueText(param1,"shengMingZhi");
         this._currRenShuLabel.htmlText = CN.replaceString(LangUtil.get("LUNHUIYAN_RENSHU_DESC"),this.jieDuanName[param1 - 1]);
         this._zhiYeRenShuLabel.htmlText = this.renShuNames[0] + _loc3_.zhiYeRenShu;
         this._shiJieRenShuLabel.htmlText = this.renShuNames[1] + _loc3_.shiJieRenShu;
         this.changeTiShengBtnState();
         this.setImageFilters(param1);
         this.createSkillPanel(param1);
      }
      
      override protected function createChildren() : void
      {
         var _loc2_:ProgramButton = null;
         setSize(421,367);
         setSkin(MPane_background);
         this._upPanel = new Sprite();
         this._upPanel.x = UIConfig.BORDER_GAP;
         this._upPanel.y = UIConfig.BORDER_GAP;
         addChild(this._upPanel);
         this._descField = new TextArea2();
         this._descField.paddingH = this._descField.paddingV = 0;
         this._descField.hasGlow = true;
         this._descField.setSize(150,160);
         this._descField.setPosition(15,2);
         this._descField.htmlText = LangUtil.get("LUNHUIYAN_DESC_TEXT");
         this._upPanel.addChild(this._descField);
         var _loc1_:ProgramButton = new ProgramButton();
         _loc1_.name = "left";
         _loc1_.x = this._descField.x + 2;
         _loc1_.y = this._descField.y + this._descField.height + 2;
         _loc1_.style = {"upSkin":"UISwf_LunHuiYanBtn_LeftBtn"};
         _loc1_.addEventListener(MouseEvent.CLICK,this.rightOrLeftBtnHandler);
         this._upPanel.addChild(_loc1_);
         this.lunHuiName = new MTextInput2(false);
         this.lunHuiName.enableInput = false;
         this.lunHuiName.width = 100;
         this.lunHuiName.text = "-";
         this.lunHuiName.setPosition(this._descField.x + 25,this._descField.y + this._descField.height + 2);
         this._upPanel.addChild(this.lunHuiName);
         _loc2_ = new ProgramButton();
         _loc2_.name = "right";
         _loc2_.x = this.lunHuiName.x + this.lunHuiName.width + 2;
         _loc2_.y = _loc1_.y;
         _loc2_.style = {"upSkin":"UISwf_LunHuiYanBtn_RightBtn"};
         _loc2_.addEventListener(MouseEvent.CLICK,this.rightOrLeftBtnHandler);
         this._upPanel.addChild(_loc2_);
         this._tiShengBtn = new MButtonF();
         this._tiShengBtn.width = UIConfig.btn_width_six;
         this._tiShengBtn.x = this.lunHuiName.x + 8;
         this._tiShengBtn.y = this.lunHuiName.y + this.lunHuiName.height + 2;
         this._tiShengBtn.text = LangUtil.get("LUNHUIYAN_TISHENGBTN_NAME");
         this._tiShengBtn.enabled = false;
         this._upPanel.addChild(this._tiShengBtn);
         this._tiShengBtn.addEventListener(MouseEvent.CLICK,this.tiShengLunHuiYanHandler);
         this.skin = new MPane_background();
         this.skin.width = 240;
         this.skin.height = 208;
         this.skin.x = this._descField.x + this._descField.width + 8;
         this.skin.y = 0;
         this._upPanel.addChild(this.skin);
         var _loc3_:UISwfMovieClipAgent = new UISwfMovieClipAgent("UISwf_LunHuiYanUI_WaiDao",true);
         if(_loc3_.content)
         {
            this.onComplete(null);
         }
         else
         {
            ProgressView.showProgress(this.skin);
            _loc3_.mcIgnoreLoading.addEventListener(Event.COMPLETE,this.onComplete);
         }
         this._downPanel = new Sprite();
         this._downPanel.x = UIConfig.BORDER_GAP;
         this._downPanel.y = this._upPanel.y + this._upPanel.height;
         addChild(this._downPanel);
         var _loc4_:Sprite = new MPane_background();
         _loc4_.x = -2;
         _loc4_.width = 416;
         _loc4_.height = 367 - this._upPanel.height - 10;
         this._downPanel.addChild(_loc4_);
         this._currShuXingLabel = BaseUtil.getLabel("");
         this._currShuXingLabel.width = 205;
         this._currShuXingLabel.adjustContent = false;
         this._currShuXingLabel.setPosition(_loc4_.x + 10,_loc4_.y + 8);
         this._currShuXingLabel.htmlText = LangUtil.get("LUNHUIYAN_SHUXING_DESC");
         _loc4_.addChild(this._currShuXingLabel);
         this.shuXingNames = LangUtil.get("LUNHUIYAN_SHUXING_NAMES").split("#");
         var _loc5_:int = this._currShuXingLabel.y + this._currShuXingLabel.height + 2;
         this._gongJiLabel = this.createLabel(_loc4_,this.shuXingNames[0],200);
         this._gongJiLabel.setPosition(this._currShuXingLabel.x,_loc5_,false);
         var _loc8_:int = this._gongJiLabel.height;
         this._fangYuLabel = this.createLabel(_loc4_,this.shuXingNames[1],200);
         this._fangYuLabel.setPosition(this._currShuXingLabel.x,_loc5_ + _loc8_,false);
         this._shanBiLabel = this.createLabel(_loc4_,this.shuXingNames[2],200);
         this._shanBiLabel.setPosition(this._currShuXingLabel.x,_loc5_ + _loc8_ * 2,false);
         this._baoJiLabel = this.createLabel(_loc4_,this.shuXingNames[3],200);
         this._baoJiLabel.setPosition(this._currShuXingLabel.x,_loc5_ + _loc8_ * 3,false);
         this._shengMingLabel = this.createLabel(_loc4_,this.shuXingNames[4],200);
         this._shengMingLabel.setPosition(this._currShuXingLabel.x,_loc5_ + _loc8_ * 4,false);
         this._currRenShuLabel = BaseUtil.getLabel("");
         this._currRenShuLabel.width = 195;
         this._currRenShuLabel.adjustContent = false;
         this._currRenShuLabel.setPosition(_loc4_.x + 220,_loc4_.y + 8);
         this._currRenShuLabel.htmlText = LangUtil.get("LUNHUIYAN_RENSHU_DESC");
         _loc4_.addChild(this._currRenShuLabel);
         this.renShuNames = LangUtil.get("LUNHUIYAN_RENSHU_NAMES").split("#");
         var _loc6_:int = this._currRenShuLabel.y + this._currRenShuLabel.height + 2;
         this._zhiYeRenShuLabel = this.createLabel(_loc4_,this.renShuNames[0],190);
         this._zhiYeRenShuLabel.setPosition(this._currRenShuLabel.x,_loc6_,false);
         this._shiJieRenShuLabel = this.createLabel(_loc4_,this.renShuNames[1],190);
         this._shiJieRenShuLabel.setPosition(this._currRenShuLabel.x,_loc6_ + this._zhiYeRenShuLabel.height,false);
         var _loc7_:DisplayObject = new LineHPicF();
         _loc7_.width = _loc4_.width;
         _loc7_.x = _loc4_.x;
         _loc7_.y = this._shengMingLabel.y + this._shengMingLabel.height + 2;
         _loc4_.addChild(_loc7_);
         this.skillPanel = new Sprite();
         this.skillPanel.y = _loc7_.y + 5;
         _loc4_.addChild(this.skillPanel);
         this.jieDuanName = LangUtil.get("LUNHUIYAN_JIEDUAN_NAMES").split("#");
      }
      
      private function setImageFilters(param1:int) : void
      {
         var _loc2_:Object = null;
         var _loc3_:* = undefined;
         var _loc4_:Sprite = null;
         var _loc5_:Array = null;
         var _loc6_:String = null;
         var _loc7_:int = 0;
         var _loc8_:Array = null;
         for each(_loc2_ in this.buttons)
         {
            for(_loc3_ in _loc2_)
            {
               TraceUtil.debugTrace("myKey." + _loc3_ + " = " + _loc2_[_loc3_],"id=====   " + param1);
               _loc4_ = _loc2_[_loc3_] as Sprite;
               _loc5_ = _loc3_.split("_");
               _loc6_ = _loc5_[0];
               _loc7_ = int(_loc5_[1]);
               _loc8_ = [];
               _loc4_.filters = null;
               if(_loc7_ > this.currIndex)
               {
                  _loc8_.push(StyleUtil.getGrayFilter());
               }
               if(_loc7_ == param1)
               {
                  if(_loc7_ <= this.currIndex)
                  {
                     _loc8_ = [];
                  }
                  _loc8_.push(BaseUtil.getGlowFilter(16711680,2,4)[0]);
               }
               _loc4_.filters = _loc8_;
               if(this.currIndex == this.buttons.length)
               {
                  if(_loc7_ == this.buttons.length + 1)
                  {
                     _loc4_.filters = null;
                  }
               }
               TraceUtil.debugTrace(_loc4_.filters);
            }
         }
      }
      
      private function onInEffectend() : void
      {
      }
      
      private function lastJieDuan() : void
      {
         this._tiShengBtn.enabled = false;
         this._tiShengBtn.text = LangUtil.get("LUNHUIYAN_DACHENG_BTN");
      }
      
      private function tiShengLunHuiYanHandler(param1:MouseEvent) : void
      {
         TraceUtil.debugTrace("提升轮回眼界面");
         if(!this.tiShengLunHuiYanWin)
         {
            this.tiShengLunHuiYanWin = new LunHuiYanTiShengWindow();
            this.tiShengLunHuiYanWin.x = -12;
            addChild(this.tiShengLunHuiYanWin);
            this.tiShengLunHuiYanWin.closeFun = this.closeTiShengWindow;
            this._maskView = new Shape();
            this._maskView.x = -12;
            this._maskView.y = height - this.tiShengLunHuiYanWin.height + 8;
            addChild(this._maskView);
            this._maskView.graphics.clear();
            this._maskView.graphics.beginFill(0,0);
            this._maskView.graphics.drawRect(0,0,this.tiShengLunHuiYanWin.width,this.tiShengLunHuiYanWin.height);
            this._maskView.graphics.endFill();
            this.tiShengLunHuiYanWin.mask = this._maskView;
         }
         this.tiShengLunHuiYanWin.visible = true;
         this.tiShengLunHuiYanWin.updateView();
         this.tiShengLunHuiYanWin.y = height + 8;
         TweenLite.to(this.tiShengLunHuiYanWin,0.6,{
            "y":height - this.tiShengLunHuiYanWin.height + 8,
            "onComplete":this.onInEffectend
         });
      }
      
      public function onLunHuiYan_updateStatus(param1:int, param2:int) : void
      {
         this.currIndexCopy = this.currIndex = param1;
         this.currJinHunCount = param2;
         var _loc3_:LunHuiYanPropInfo = LunHuiYanManager.getInstance().allData["stage" + this.currIndex];
         if(param2 >= _loc3_.maxJingHun)
         {
            this.tiShengLunHuiYan();
         }
         this.updateInfo(this.currIndexCopy,param2);
      }
      
      private function clickLunHuiYanBtnHandler(param1:MouseEvent) : void
      {
         var _loc2_:String = (param1.currentTarget as Sprite).name;
         var _loc3_:Array = _loc2_.split("_");
         this.currIndexCopy = int(_loc3_[1]);
         this.updateInfo(this.currIndexCopy);
      }
      
      private function onComplete(param1:Event) : void
      {
         if(param1)
         {
            ProgressView.hideProgress(this);
         }
         this.createLunHuiYanBtn(this.skin,"WaiDao_9",false);
         this.createLunHuiYanBtn(this.skin,"Bg_8",true);
         this.createLunHuiYanBtn(this.skin,"XiuLuo_5",true);
         this.createLunHuiYanBtn(this.skin,"TianDao_2",true);
         this.createLunHuiYanBtn(this.skin,"EGui_6",true);
         this.createLunHuiYanBtn(this.skin,"DiYu_7",true);
         this.createLunHuiYanBtn(this.skin,"RenJian_4",true);
         this.createLunHuiYanBtn(this.skin,"ChuSheng_3",true);
         this._jinDuBar = this.createBar(this.skin,"",200);
         this._jinDuBar.x = 20;
         this._jinDuBar.y = 185;
         this._jinDuBar.setData(LunHuiYanManager.getInstance().currJingHunCount,LunHuiYanManager.getInstance().allData["stage" + LunHuiYanManager.getInstance().currJieShu].maxJingHun);
      }
      
      private function rightOrLeftBtnHandler(param1:MouseEvent) : void
      {
         var _loc2_:String = (param1.currentTarget as Sprite).name;
         if(this.currIndexCopy > 1)
         {
            if(_loc2_ == "left")
            {
               --this.currIndexCopy;
               this.updateInfo(this.currIndexCopy);
            }
         }
         if(this.currIndexCopy < this.jieDuanName.length)
         {
            if(_loc2_ == "right")
            {
               this.currIndexCopy += 1;
               this.updateInfo(this.currIndexCopy);
            }
         }
      }
      
      private function tiShengLunHuiYan() : void
      {
         var _loc1_:int = this.currIndex + 1;
         if(this.currIndex == this.jieDuanName.length)
         {
            _loc1_ = this.currIndex;
         }
         var _loc2_:LunHuiYanPropInfo = LunHuiYanManager.getInstance().allData["stage" + _loc1_];
         this._tiShengBtn.enabled = true;
         var _loc3_:String = StringTool.getItemString(_loc2_.needItemID);
         var _loc4_:String = _loc2_.mingZi;
         var _loc5_:String = CN.replaceString(LangUtil.get("LUNHUIYAN_TISHENGBUTTON_TIP"),_loc3_,_loc4_);
         _loc5_ += this.createJiachengStr(_loc2_);
         if(!this.toolTipBtn)
         {
            this.toolTipBtn = MToolTipText.createToolTip(API.stage,this._tiShengBtn,_loc5_);
         }
         else
         {
            this.toolTipBtn.text = _loc5_;
         }
      }
      
      private function createLunHuiYanBtn(param1:Sprite, param2:String, param3:Boolean) : Sprite
      {
         var _loc4_:Array = param2.split("_");
         var _loc5_:String = _loc4_[0];
         var _loc6_:Class = ApplicationDomain.currentDomain.getDefinition("UISwf_LunHuiYanUI_" + _loc5_) as Class;
         var _loc7_:Sprite = new _loc6_() as Sprite;
         _loc7_.x = 3;
         _loc7_.y = 3;
         _loc7_.name = "" + param2;
         if(int(_loc4_[1]) > this.currIndex)
         {
            _loc7_.filters = [StyleUtil.getGrayFilter()];
         }
         if(this.currIndex == 8 && _loc5_ == "Bg")
         {
            _loc7_.filters = null;
         }
         param1.addChild(_loc7_);
         if(param3)
         {
            _loc7_.buttonMode = _loc7_.useHandCursor = true;
            _loc7_.addEventListener(MouseEvent.CLICK,this.clickLunHuiYanBtnHandler);
         }
         var _loc8_:Object = {};
         _loc8_[param2] = _loc7_;
         this.buttons.push(_loc8_);
         return _loc7_;
      }
      
      public function showInfo(param1:int, param2:int, param3:Array = null) : void
      {
         this.currIndexCopy = this.currIndex = param1;
         this.currJinHunCount = param2;
         this.otherSkills = param3;
         this.updateInfo(param1,param2);
      }
      
      private function createLabel(param1:Sprite, param2:String, param3:Number = 62) : MLabel
      {
         var _loc4_:MLabel = BaseUtil.getLabel("");
         _loc4_.htmlText = param2;
         var _loc5_:TextFormat = new TextFormat();
         _loc5_.color = UIConfig.UI_ORANGE;
         _loc5_.bold = false;
         _loc5_.font = LangUtil.get("COMMON_FONT");
         _loc4_.textFormat = _loc5_;
         _loc4_.width = param3;
         param1.addChild(_loc4_);
         return _loc4_;
      }
      
      private function changeTiShengBtnState() : void
      {
         var _loc2_:int = 0;
         var _loc1_:LunHuiYanPropInfo = LunHuiYanManager.getInstance().allData["stage" + this.currIndex];
         if(this.currIndexCopy < this.currIndex)
         {
            this._tiShengBtn.enabled = false;
            this._tiShengBtn.text = LangUtil.get("LUNHUIYAN_DACHENG_BTN");
         }
         else
         {
            if(this.currIndexCopy != this.currIndex)
            {
               this._tiShengBtn.enabled = false;
            }
            else if(this.currIndexCopy == this.currIndex)
            {
               _loc2_ = LunHuiYanManager.getInstance().currJingHunCount;
               if(_loc2_ >= _loc1_.maxJingHun)
               {
                  this.tiShengLunHuiYan();
               }
               else
               {
                  this._tiShengBtn.enabled = false;
               }
            }
            this._tiShengBtn.text = LangUtil.get("LUNHUIYAN_TISHENGBTN_NAME");
         }
         if(this.currIndex == this.jieDuanName.length)
         {
            this.lastJieDuan();
         }
         if(!this._isMyLunHuiYan)
         {
            this._tiShengBtn.enabled = false;
         }
      }
      
      private function createSkillPanel(param1:int) : void
      {
         var _loc4_:int = 0;
         var _loc5_:* = undefined;
         var _loc6_:uint = 0;
         while(this.skillPanel.numChildren > 0)
         {
            this.skillPanel.removeChildAt(0);
         }
         this._skillArray = [];
         var _loc2_:uint = 0;
         while(_loc2_ < this.jieDuanName.length)
         {
            this._skillArray.push(this.createSkillBtn(_loc2_));
            _loc2_++;
         }
         var _loc3_:uint = 0;
         while(_loc3_ < this._skillArray.length)
         {
            _loc4_ = int(this._skillArray[_loc3_].x);
            _loc5_ = this._skillArray[_loc3_];
            if(this._skillArray[_loc3_].icon == null)
            {
               _loc6_ = _loc3_ + 1;
               while(_loc6_ < this._skillArray.length)
               {
                  if(this._skillArray[_loc6_].icon != null)
                  {
                     this._skillArray[_loc3_].x = this._skillArray[_loc6_].x;
                     this._skillArray[_loc6_].x = _loc4_;
                     this._skillArray[_loc3_] = this._skillArray[_loc6_];
                     this._skillArray[_loc6_] = _loc5_;
                     break;
                  }
                  _loc6_++;
               }
            }
            _loc3_++;
         }
         this._skillArray.pop();
         _loc2_ = 0;
         while(_loc2_ < this._skillArray.length)
         {
            this._skillArray[_loc2_].x = _loc2_ * 50 + 35;
            this._skillArray[_loc2_].y = 0;
            this.skillPanel.addChild(this._skillArray[_loc2_]);
            _loc2_++;
         }
      }
      
      public function updateSkillData(param1:Object) : void
      {
         TraceUtil.debugTrace("更新轮回眼技能");
         if(this.currIndexCopy == this.currIndex)
         {
            this.updateInfo(this.currIndex,this.currJinHunCount);
         }
      }
      
      public function closeTiShengWindow() : void
      {
         if(this._tiShengBtn)
         {
            TweenLite.to(this.tiShengLunHuiYanWin,0.6,{
               "y":height + 8,
               "onComplete":this.onOutEffectEnd
            });
         }
      }
      
      private function createSkillBtn(param1:int) : Sprite
      {
         var _loc5_:uint = 0;
         var _loc6_:int = 0;
         var _loc7_:Object = null;
         var _loc2_:int = param1 + 1;
         var _loc3_:Array = LunHuiYanManager.getInstance().allData["stage" + _loc2_].skills;
         var _loc4_:SkillCell = new SkillCellF();
         if(_loc3_ != null)
         {
            _loc5_ = 0;
            while(_loc5_ < _loc3_.length)
            {
               _loc6_ = int(_loc3_[_loc5_]);
               _loc7_ = this.createSkillInfo(_loc6_);
               _loc7_.jieDuanMing = this.jieDuanName[param1];
               _loc4_.isLunHuiYanSkill = true;
               _loc4_.setCellValue(_loc7_);
               _loc4_.setSkillIcon();
               _loc4_.filters = null;
               _loc4_.isMySkill = this._isMyLunHuiYan;
               _loc4_.setCanUpgrade(false);
               _loc5_++;
            }
            if(this.otherSkills != null)
            {
               _loc7_.isStudied = this.otherSkills.indexOf(_loc6_) != -1 ? true : false;
            }
            if(_loc7_.isStudied)
            {
               _loc4_.dragEnabled = true;
            }
            else
            {
               _loc4_.icon.filters = Style.getDisableFilter();
            }
         }
         _loc4_.floorText.text = " ";
         _loc4_.setFloorTextVisible(false);
         return _loc4_;
      }
      
      private function onOutEffectEnd() : void
      {
         if(this.tiShengLunHuiYanWin)
         {
            this.tiShengLunHuiYanWin.destroy();
            this.tiShengLunHuiYanWin.visible = false;
         }
      }
      
      private function createBar(param1:Sprite, param2:String, param3:Number = 40) : MBar
      {
         var _loc4_:MBar = new MBarExpF();
         _loc4_.labelText = param2;
         param1.addChild(_loc4_);
         var _loc5_:TextFormat = new TextFormat();
         _loc5_.color = UIConfig.UI_ORANGE;
         _loc5_.bold = false;
         _loc5_.font = LangUtil.get("COMMON_FONT");
         _loc4_.labelFormat = _loc5_;
         _loc4_.setLabelWidth(param3 - param3);
         _loc4_.width = param3;
         return _loc4_;
      }
   }
}

