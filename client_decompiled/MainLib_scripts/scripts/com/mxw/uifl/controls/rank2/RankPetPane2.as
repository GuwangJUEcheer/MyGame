package com.mxw.uifl.controls.rank2
{
   import com.mxw.common.API;
   import com.mxw.common.gameCommon.display.UISwfMovieClipAgent;
   import com.mxw.common.gameCommon.language.CN;
   import com.mxw.common.tools.LangUtil;
   import com.mxw.common.tools.PicTool;
   import com.mxw.common.ui.UIConfig;
   import com.mxw.data.enums.EquipmentPosition;
   import com.mxw.roles.avatar.PetSprite;
   import com.mxw.roles.enums.ActionPet;
   import com.mxw.uifl.base.controls.MBar;
   import com.mxw.uifl.base.controls.MGlowLabel;
   import com.mxw.uifl.base.controls.MLabel;
   import com.mxw.uifl.base.utils.BaseUtil;
   import flash.display.Sprite;
   import flash.text.TextFormat;
   import flash.utils.Dictionary;
   
   public class RankPetPane2 extends Sprite
   {
      
      private static const EQUIP_PARTS:Array = [EquipmentPosition.PetA,EquipmentPosition.PetD,EquipmentPosition.PetC,EquipmentPosition.PetB,EquipmentPosition.PetE];
      
      private var skillCells:Array;
      
      private var ducBar:MBar;
      
      private var bg:Sprite;
      
      private var totalText:MLabel;
      
      private var charOnlineTip:MLabel;
      
      private var recBar:MBar;
      
      private var petWuXing:MLabel;
      
      private var petName:MLabel;
      
      private var petData:Object;
      
      private var dreamPercentBar:MBar;
      
      private var attBar:MBar;
      
      private var _petMovie:PetSprite;
      
      private var icon:Sprite;
      
      private var strBar:MBar;
      
      private var cellDic:Dictionary;
      
      public function RankPetPane2()
      {
         super();
         this.initUI();
      }
      
      private function createBar(param1:String, param2:Boolean, param3:Number = 40) : MBar
      {
         var _loc4_:MBar = null;
         var _loc5_:TextFormat = null;
         if(param2)
         {
            _loc4_ = new MBarMPF();
            _loc4_.labelText = "";
            _loc4_.setLabelWidth(param3 - param3);
         }
         else
         {
            _loc4_ = new MBarExpF();
            _loc4_.labelText = param1;
            _loc5_ = new TextFormat();
            _loc5_.color = UIConfig.UI_ORANGE;
            _loc5_.bold = false;
            _loc5_.font = LangUtil.get("COMMON_FONT");
            _loc4_.labelFormat = _loc5_;
            _loc4_.setLabelWidth(60);
         }
         _loc4_.width = param3;
         return _loc4_;
      }
      
      public function onPetInfo(param1:Object) : void
      {
         var _loc2_:int = 0;
         var _loc3_:Object = null;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         this.petData = param1;
         if(!this.petData)
         {
            return;
         }
         this.removeData();
         if(param1.charId == -1)
         {
            this.charOnlineTip.visible = true;
         }
         else
         {
            this.charOnlineTip.visible = false;
            this.setImgPet(param1.petSkin);
            this.dreamPercentBar.setData(param1.dreamCurrent,param1.dreamMax);
            for each(_loc3_ in param1.equips)
            {
               _loc2_ = EquipmentPosition.getItemEquipPosition(_loc3_.id);
               if(this.cellDic[_loc2_])
               {
                  this.cellDic[_loc2_].setCellData(_loc3_,param1.charId == API.dataCenter.stats.id);
               }
            }
            this.petName.htmlText = CN.replaceString(CN.RANK_PET_NAME,param1.name);
            this.petWuXing.htmlText = CN.replaceString(CN.RANK_PET_WU_XING,param1.wuXing);
            _loc4_ = param1.atkPotential + param1.defPotential + param1.dexPotential + param1.phyPotential;
            this.totalText.htmlText = CN.replaceString(CN.PETINFOWINDOW_CHENG_ZHANG_QIAN_lI_ZONG_ZHI,_loc4_);
            this.attBar.setData(param1.atkPotential,param1.atkPotentialMax);
            this.recBar.setData(param1.defPotential,param1.defPotentialMax);
            this.ducBar.setData(param1.dexPotential,param1.dexPotentialMax);
            this.strBar.setData(param1.phyPotential,param1.phyPotentialMax);
            _loc5_ = int(param1.skills.length);
            _loc6_ = 0;
            while(_loc6_ < _loc5_)
            {
               if(this.skillCells[_loc6_])
               {
                  this.skillCells[_loc6_].setCellValue(param1.skills[_loc6_]);
               }
               _loc6_++;
            }
         }
      }
      
      private function createEquipCell() : void
      {
         var _loc2_:RankPetPaneCell2 = null;
         var _loc5_:int = 0;
         var _loc1_:int = int(CN.PET_EQUIP_STRS.length);
         var _loc3_:int = 5;
         var _loc4_:int = 5;
         _loc5_ = 187;
         var _loc6_:int = 0;
         while(_loc6_ < _loc1_)
         {
            _loc2_ = new RankPetPaneCell2();
            _loc2_.part = EQUIP_PARTS[_loc6_];
            _loc2_.equipNameText.text = CN.PET_EQUIP_STRS[_loc6_];
            this.cellDic[EQUIP_PARTS[_loc6_]] = _loc2_;
            if(_loc6_ > 3)
            {
               _loc2_.y = _loc2_.height + 15;
               _loc2_.x = _loc2_.width + 10;
            }
            else if(_loc6_ > 1)
            {
               _loc2_.y = _loc3_;
               _loc2_.x = _loc5_;
               _loc3_ += _loc2_.height + 10;
            }
            else
            {
               _loc2_.y = _loc4_;
               _loc2_.x = 5;
               _loc4_ += _loc2_.height + 10;
            }
            addChild(_loc2_);
            _loc6_++;
         }
      }
      
      private function initUI() : void
      {
         var _loc2_:Sprite = null;
         var _loc3_:Array = null;
         this.bg = new UISwfMovieClipAgent("UISwf_RankWindow_PetBg",true).mcIgnoreLoading;
         this.bg.mouseChildren = this.bg.mouseEnabled = false;
         addChild(this.bg);
         this.cellDic = new Dictionary();
         this.createEquipCell();
         this.dreamPercentBar = this.createBar("",true,140);
         this.dreamPercentBar.x = 50;
         this.dreamPercentBar.y = 96;
         this.dreamPercentBar.height = 14;
         addChild(this.dreamPercentBar);
         this.petName = this.cretateLabel(150,0,113,UIConfig.UI_ORANGE);
         this.petName.htmlText = CN.replaceString(CN.RANK_PET_NAME,"----");
         this.petWuXing = this.cretateLabel(80,163,113,UIConfig.UI_ORANGE);
         this.petWuXing.htmlText = CN.replaceString(CN.RANK_PET_WU_XING,0);
         var _loc1_:Sprite = new UISwfMovieClipAgent("UISwf_RankWindow_Line",true).mcIgnoreLoading;
         _loc1_.width = 230;
         _loc1_.height = 2;
         _loc1_.x = 0;
         _loc1_.y = 132;
         addChild(_loc1_);
         this.totalText = this.cretateLabel(230,0,133,UIConfig.UI_YELLOW);
         this.totalText.htmlText = CN.replaceString(CN.PETINFOWINDOW_CHENG_ZHANG_QIAN_lI_ZONG_ZHI,0);
         _loc2_ = new UISwfMovieClipAgent("UISwf_RankWindow_Line",true).mcIgnoreLoading;
         _loc2_.width = 230;
         _loc2_.height = 2;
         _loc2_.x = 0;
         _loc2_.y = 154;
         addChild(_loc2_);
         _loc3_ = LangUtil.get("RANKPETPANEL2_STRING").split("#");
         this.attBar = this.createBar(_loc3_[0],false,160);
         this.attBar.y = 156;
         addChild(this.attBar);
         this.recBar = this.createBar(_loc3_[1],false,160);
         this.recBar.y = 171;
         addChild(this.recBar);
         this.ducBar = this.createBar(_loc3_[2],false,160);
         this.ducBar.y = 186;
         addChild(this.ducBar);
         this.strBar = this.createBar(_loc3_[3],false,160);
         this.strBar.y = 201;
         addChild(this.strBar);
         this.createSkillCell();
         this.charOnlineTip = BaseUtil.getLabel2(CN.ON_LINE_PLAYER,this.bg.width,UIConfig.UI_YELLOW);
         this.charOnlineTip.x = 70;
         this.charOnlineTip.y = 30;
         this.charOnlineTip.text = CN.ON_LINE_PLAYER;
         addChild(this.charOnlineTip);
      }
      
      private function setImgPet(param1:int) : void
      {
         this._petMovie = new PetSprite(this);
         this._petMovie.skin = param1;
         this._petMovie.setAction(ActionPet.stand0);
         this._petMovie.render();
         this._petMovie.play();
         this._petMovie.x = this.bg.width >> 1;
         this._petMovie.y = this.bg.height - 19;
         this._petMovie.mouseChildren = this._petMovie.mouseEnabled = false;
         this.bg.addChild(this._petMovie);
         API.customHander.addTick(this._petMovie);
      }
      
      public function setTitle(param1:int) : void
      {
         this.removeTitle();
         this.icon = PicTool.getPaiHangIcon(param1);
         this.icon.x = 117;
         this.icon.y = 30;
         addChild(this.icon);
      }
      
      public function removeData() : void
      {
         var _loc1_:RankPetPaneCell2 = null;
         var _loc2_:Object = null;
         var _loc3_:RankPetSkillCell2 = null;
         for(_loc2_ in this.cellDic)
         {
            _loc1_ = this.cellDic[_loc2_];
            _loc1_.removeData();
         }
         if(this._petMovie)
         {
            this.bg.removeChild(this._petMovie);
            API.customHander.removeTick(this._petMovie);
            this._petMovie = null;
         }
         this.petName.htmlText = CN.replaceString(CN.RANK_PET_NAME,"");
         this.petWuXing.htmlText = CN.replaceString(CN.RANK_PET_WU_XING,"");
         this.totalText.htmlText = CN.replaceString(CN.PETINFOWINDOW_CHENG_ZHANG_QIAN_lI_ZONG_ZHI,"");
         this.dreamPercentBar.setData(0,0);
         this.attBar.setData(0,0);
         this.recBar.setData(0,0);
         this.ducBar.setData(0,0);
         this.strBar.setData(0,0);
         for each(_loc3_ in this.skillCells)
         {
            _loc3_.removeData();
         }
      }
      
      private function cretateLabel(param1:Number, param2:Number, param3:Number, param4:uint = 16777215) : MLabel
      {
         var _loc5_:MLabel = new MGlowLabel();
         _loc5_.adjustContent = false;
         _loc5_.showTip = false;
         var _loc6_:TextFormat = new TextFormat();
         _loc6_.size = 12;
         _loc6_.align = "left";
         _loc6_.color = param4;
         _loc5_.textFormat = _loc6_;
         _loc5_.setSize(param1,20);
         _loc5_.setPosition(param2,param3);
         _loc5_.doubleClickEnabled = false;
         addChild(_loc5_);
         return _loc5_;
      }
      
      public function removeTitle() : void
      {
         if(this.icon)
         {
            removeChild(this.icon);
            this.icon = null;
         }
      }
      
      private function createSkillCell() : void
      {
         var _loc1_:RankPetSkillCell2 = null;
         var _loc2_:int = 0;
         this.skillCells = [];
         _loc2_ = 5;
         var _loc3_:int = 218;
         var _loc4_:int = 5;
         var _loc5_:int = _loc3_ + 42;
         var _loc6_:uint = 0;
         while(_loc6_ < 8)
         {
            _loc1_ = new RankPetSkillCell2();
            if(_loc6_ > 3)
            {
               _loc1_.x = _loc4_;
               _loc1_.y = _loc5_;
               _loc4_ += _loc1_.width + 20;
            }
            else
            {
               _loc1_.x = _loc2_;
               _loc1_.y = _loc3_;
               _loc2_ += _loc1_.width + 20;
            }
            addChild(_loc1_);
            this.skillCells.push(_loc1_);
            _loc6_++;
         }
      }
   }
}

