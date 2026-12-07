package com.mxw.uifl.controls.yiZhi
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.spirit.SpiritNpcStat;
   import com.mxw.uifl.base.controls.MButton3;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.controls.ProgramButton;
   import com.mxw.uifl.base.controls.TextArea2;
   import com.mxw.uifl.base.controls.tips.MToolTipText;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import flash.events.MouseEvent;
   
   public class TeacherPanel extends Sprite
   {
      
      public var packBtn:ProgramButton;
      
      private var _currentPao:int = -1;
      
      public var pickAllBtn:MButton3;
      
      private var _techers:Array = [];
      
      private var _todayLabel:MLabel;
      
      private var _teacherContainer:Sprite;
      
      public var studyAllBtn:MButton3;
      
      private var _descField:TextArea2;
      
      public var sellAllBtn:MButton3;
      
      public var backBtn:MButton3;
      
      public function TeacherPanel()
      {
         super();
         this.drawSkin();
         this.createChildren();
      }
      
      public function updateNpcStatus(param1:Array, param2:int, param3:Boolean) : void
      {
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:TeacherCell = null;
         this._todayLabel.htmlText = CN.replaceString(LangUtil.get("YIZHI_TODAY_STUDY_DESC"),param2);
         this.studyAllBtn.visible = param3;
         if(param1)
         {
            _loc4_ = int(param1.length);
            _loc5_ = 0;
            _loc6_ = 0;
            while(_loc6_ < _loc4_)
            {
               _loc7_ = this._techers[_loc6_];
               if(param1[_loc6_] == SpiritNpcStat.DARK)
               {
                  if(_loc6_ == 3)
                  {
                     _loc7_.setZhaoHunButtonVisible(param3);
                  }
                  _loc7_.lightTeacher(false);
               }
               else
               {
                  _loc7_.lightTeacher(true);
                  _loc5_ = _loc6_;
               }
               _loc6_++;
            }
            this.onSpirit_lightNpc(_loc5_);
         }
      }
      
      private function openPackHandler(param1:MouseEvent) : void
      {
         API.ui.content.setDOShow(UIConfig.YI_ZHI_PACK_WINDOW,true);
      }
      
      private function studyAllHandler(param1:MouseEvent) : void
      {
         API.client.requestSpirit_learnAll();
      }
      
      private function createChildren() : void
      {
         this.backBtn = BaseUtil.getButtonBySkin(CN.BACK_UP_SKIN);
         this.backBtn.x = width - 98;
         addChild(this.backBtn);
         this.backBtn.addEventListener(MouseEvent.CLICK,this.backMainTownHandler);
         this.sellAllBtn = BaseUtil.getButtonBySkin(CN.SELL_UP_SKIN);
         this.sellAllBtn.x = this.backBtn.x - this.sellAllBtn.width - 10;
         addChild(this.sellAllBtn);
         this.sellAllBtn.addEventListener(MouseEvent.CLICK,this.sellAllHandler);
         this.pickAllBtn = BaseUtil.getButtonBySkin(CN.PICK_UP_BUTTON_SKIN);
         this.pickAllBtn.x = this.sellAllBtn.x - this.pickAllBtn.width - 10;
         addChild(this.pickAllBtn);
         this.pickAllBtn.addEventListener(MouseEvent.CLICK,this.pickAllHandler);
         this.studyAllBtn = BaseUtil.getButtonBySkin(CN.YIJIANXUEXI_SKIN);
         this.studyAllBtn.x = this.pickAllBtn.x - this.studyAllBtn.width - 10;
         addChild(this.studyAllBtn);
         this.studyAllBtn.addEventListener(MouseEvent.CLICK,this.studyAllHandler);
         this.sellAllBtn.y = this.pickAllBtn.y = -30;
         this.backBtn.y = -33;
         this.studyAllBtn.y = -35;
         this._teacherContainer = new Sprite();
         this._teacherContainer.x = 14;
         this._teacherContainer.y = 16;
         addChild(this._teacherContainer);
         this.createTeachers();
         this._todayLabel = BaseUtil.getLabel("");
         this._todayLabel.adjustContent = false;
         this._todayLabel.width = 218;
         this._todayLabel.setPosition(382,0);
         addChild(this._todayLabel);
         this._descField = new TextArea2();
         this._descField.paddingH = this._descField.paddingV = 0;
         this._descField.hasGlow = true;
         this._descField.setPosition(this._todayLabel.x,this._todayLabel.y + 18);
         this._descField.setSize(226,70);
         addChild(this._descField);
         addChild(this._teacherContainer);
         this._descField.htmlText = LangUtil.get("YIZHI_LEAVE_DESC");
         this.packBtn = new ProgramButton();
         this.packBtn.style = {"upSkin":"UISwf_yizhi_openPackUpSkin"};
         this.packBtn.x = width - this.packBtn.width - 15;
         this.packBtn.y = this._teacherContainer.y;
         addChild(this.packBtn);
         this.packBtn.addEventListener(MouseEvent.CLICK,this.openPackHandler);
         MToolTipText.createToolTip(API.stage,this.packBtn,LangUtil.get("YIZHI_OPEN_PACK_TOOLTIP"));
      }
      
      private function drawSkin() : void
      {
         var _loc1_:DisplayObject = new UISwfMovieClipAgent("UISwf_yizhi_npcBg",true).mcIgnoreLoading;
         addChild(_loc1_);
      }
      
      private function onSpirit_lightNpc(param1:int) : void
      {
         var _loc2_:TeacherCell = null;
         if(this._currentPao >= 0)
         {
            _loc2_ = this._techers[this._currentPao];
            _loc2_.showPaoPao(false);
         }
         _loc2_ = this._techers[param1];
         _loc2_.showPaoPao(true);
         this._currentPao = param1;
      }
      
      private function createTeachers() : void
      {
         var _loc2_:Number = NaN;
         var _loc3_:int = 0;
         var _loc4_:Object = null;
         var _loc5_:TeacherCell = null;
         var _loc1_:Object = YiZhiManager.getInstance().getTeacherData();
         if(_loc1_)
         {
            _loc2_ = 0;
            _loc3_ = 0;
            while(_loc3_ < 5)
            {
               _loc4_ = _loc1_["NPC" + _loc3_];
               _loc5_ = new TeacherCell(_loc4_,_loc3_);
               _loc5_.x = _loc2_;
               this._teacherContainer.addChild(_loc5_);
               _loc2_ += 76;
               this._techers.push(_loc5_);
               _loc3_++;
            }
         }
      }
      
      private function pickAllHandler(param1:MouseEvent) : void
      {
         API.client.requestSpirit_pickUpAll();
      }
      
      public function destroy() : void
      {
         var _loc1_:TeacherCell = null;
         this.backBtn.removeEventListener(MouseEvent.CLICK,this.backMainTownHandler);
         this.sellAllBtn.removeEventListener(MouseEvent.CLICK,this.sellAllHandler);
         this.pickAllBtn.removeEventListener(MouseEvent.CLICK,this.pickAllHandler);
         this.packBtn.removeEventListener(MouseEvent.CLICK,this.openPackHandler);
         if(this._techers)
         {
            for each(_loc1_ in this._techers)
            {
               _loc1_.destroy();
            }
         }
         this._techers = null;
         BaseUtil.removeAllChild(this._teacherContainer);
         BaseUtil.removeAllChild(this);
      }
      
      private function sellAllHandler(param1:MouseEvent) : void
      {
         API.client.requestSpirit_sellAll();
      }
      
      private function backMainTownHandler(param1:MouseEvent) : void
      {
         API.ui.content.setDOShow(UIConfig.YI_ZHI_STUDY_WINDOW,false);
      }
   }
}

